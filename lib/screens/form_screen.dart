import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/pegawai_model.dart';
import '../services/pegawai_service.dart';

class FormScreen extends StatefulWidget {
  final Pegawai? pegawai;
  const FormScreen({super.key, this.pegawai});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final PegawaiService _service = PegawaiService();

  final _namaController = TextEditingController();
  final _posisiController = TextEditingController();
  final _gajiController = TextEditingController();
  final _alamatController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  File? _fotoFile;
  Uint8List? _webImageBytes;
  String? _fotoUrl;
  bool _isLoading = false;
  bool _isGpsLoading = false;
  bool get _isEdit => widget.pegawai != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final p = widget.pegawai!;
      _namaController.text = p.nama;
      _posisiController.text = p.posisi;
      _gajiController.text = p.gaji.toString();
      _alamatController.text = p.alamat ?? '';
      _latController.text = p.latitude?.toString() ?? '';
      _lngController.text = p.longitude?.toString() ?? '';
      _fotoUrl = p.foto;
    } else {
      _getLocation();
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _posisiController.dispose();
    _gajiController.dispose();
    _alamatController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _getLocation() async {
    setState(() => _isGpsLoading = true);

    try {
      if (!kIsWeb) {
        final status = await Permission.location.request();
        if (!status.isGranted) {
          _showSnackbar('Izin lokasi ditolak', isError: true);
          setState(() => _isGpsLoading = false);
          return;
        }
      }

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackbar(
          'GPS tidak aktif, nyalakan GPS terlebih dahulu',
          isError: true,
        );
        setState(() => _isGpsLoading = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnackbar('Izin lokasi ditolak', isError: true);
          setState(() => _isGpsLoading = false);
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latController.text = position.latitude.toStringAsFixed(6);
        _lngController.text = position.longitude.toStringAsFixed(6);
        _isGpsLoading = false;
      });
    } catch (e) {
      setState(() => _isGpsLoading = false);
      _showSnackbar('Gagal mendapatkan lokasi: $e', isError: true);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (!kIsWeb && source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!status.isGranted) {
          _showSnackbar('Izin kamera ditolak', isError: true);
          return;
        }
      }

      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 800,
      );

      if (picked != null) {
        if (kIsWeb) {
          final bytes = await picked.readAsBytes();
          setState(() {
            _webImageBytes = bytes;
            _fotoFile = File(picked.path);
          });
        } else {
          setState(() {
            _fotoFile = File(picked.path);
          });
        }
      }
    } catch (e) {
      _showSnackbar('Gagal memilih foto: $e', isError: true);
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Sumber Foto',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              if (!kIsWeb)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF1A237E),
                    child: Icon(Icons.camera_alt_rounded, color: Colors.white),
                  ),
                  title: const Text('Kamera'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF1A237E),
                  child: Icon(Icons.photo_library_rounded, color: Colors.white),
                ),
                title: const Text('Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? fotoUrl = _fotoUrl;

      if (_fotoFile != null) {
        fotoUrl = await _service.uploadFoto(
          _fotoFile!,
          webBytes: _webImageBytes,
        );
      }

      final pegawai = Pegawai(
        id: widget.pegawai?.id,
        nama: _namaController.text.trim(),
        posisi: _posisiController.text.trim(),
        gaji: int.parse(_gajiController.text.trim()),
        foto: fotoUrl,
        latitude: double.tryParse(_latController.text),
        longitude: double.tryParse(_lngController.text),
        alamat: _alamatController.text.trim(),
      );

      if (_isEdit) {
        await _service.update(pegawai);
        _showSnackbar('Data berhasil diperbarui');
      } else {
        await _service.insert(pegawai);
        _showSnackbar('Data berhasil ditambahkan');
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackbar('Gagal menyimpan: $e', isError: true);
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF1A237E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildFotoWidget() {
    if (kIsWeb) {
      if (_webImageBytes != null) {
        return Image.memory(_webImageBytes!, fit: BoxFit.cover);
      }
    } else {
      if (_fotoFile != null) {
        return Image.file(_fotoFile!, fit: BoxFit.cover);
      }
    }
    if (_fotoUrl != null && _fotoUrl!.isNotEmpty) {
      return Image.network(
        _fotoUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _iconFoto(),
      );
    }
    return _iconFoto();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _isEdit ? 'Edit Pegawai' : 'Tambah Pegawai',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF1A237E),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(child: _buildFotoWidget()),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Ketuk untuk memilih foto',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 24),

              _sectionLabel('Informasi Pegawai'),
              const SizedBox(height: 12),
              _buildField(
                controller: _namaController,
                label: 'Nama Lengkap',
                icon: Icons.person_outline,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 12),
              _buildField(
                controller: _posisiController,
                label: 'Posisi / Jabatan',
                icon: Icons.work_outline,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Posisi tidak boleh kosong' : null,
              ),
              const SizedBox(height: 12),
              _buildField(
                controller: _gajiController,
                label: 'Gaji',
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Gaji tidak boleh kosong';
                  if (int.tryParse(v) == null) return 'Gaji harus berupa angka';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _buildField(
                controller: _alamatController,
                label: 'Alamat',
                icon: Icons.home_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  _sectionLabel('Lokasi GPS'),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _isGpsLoading ? null : _getLocation,
                    icon: _isGpsLoading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location_rounded, size: 16),
                    label: Text(
                      _isGpsLoading ? 'Mendeteksi...' : 'Deteksi Ulang',
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF1A237E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      controller: _latController,
                      label: 'Latitude',
                      icon: Icons.location_on_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildField(
                      controller: _lngController,
                      label: 'Longitude',
                      icon: Icons.location_on_outlined,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _simpan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          _isEdit ? 'Simpan Perubahan' : 'Tambah Pegawai',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconFoto() {
    return const Icon(
      Icons.add_a_photo_rounded,
      size: 40,
      color: Color(0xFF1A237E),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1A237E),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1A237E), size: 20),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1A237E), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
