import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/pegawai_model.dart';
import '../services/pegawai_service.dart';
import 'form_screen.dart';

class DetailScreen extends StatelessWidget {
  final Pegawai pegawai;

  const DetailScreen({super.key, required this.pegawai});

  @override
  Widget build(BuildContext context) {
    final formatGaji = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: const Color(0xFF1A237E),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  pegawai.foto != null && pegawai.foto!.isNotEmpty
                      ? Image.network(
                          pegawai.foto!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _fotoFallback(),
                        )
                      : _fotoFallback(),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF1A237E).withOpacity(0.8),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pegawai.nama,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          pegawai.posisi,
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FormScreen(pegawai: pegawai),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_rounded),
                tooltip: 'Edit',
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionCard(
                    title: 'Informasi Pegawai',
                    children: [
                      _infoRow(
                        icon: Icons.badge_outlined,
                        label: 'ID Pegawai',
                        value: '#${pegawai.id}',
                      ),
                      _divider(),
                      _infoRow(
                        icon: Icons.work_outline,
                        label: 'Posisi',
                        value: pegawai.posisi,
                      ),
                      _divider(),
                      _infoRow(
                        icon: Icons.payments_outlined,
                        label: 'Gaji',
                        value: formatGaji.format(pegawai.gaji),
                        valueColor: const Color(0xFF1A237E),
                        valueBold: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _sectionCard(
                    title: 'Alamat',
                    children: [
                      _infoRow(
                        icon: Icons.home_outlined,
                        label: 'Alamat',
                        value:
                            pegawai.alamat != null && pegawai.alamat!.isNotEmpty
                            ? pegawai.alamat!
                            : '-',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _sectionCard(
                    title: 'Lokasi GPS',
                    children: [
                      _infoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Latitude',
                        value: pegawai.latitude != null
                            ? pegawai.latitude!.toStringAsFixed(6)
                            : '-',
                      ),
                      _divider(),
                      _infoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Longitude',
                        value: pegawai.longitude != null
                            ? pegawai.longitude!.toStringAsFixed(6)
                            : '-',
                      ),
                      if (pegawai.latitude != null &&
                          pegawai.longitude != null) ...[
                        _divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A237E).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(
                                  0xFF1A237E,
                                ).withOpacity(0.15),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.map_outlined,
                                  color: Color(0xFF1A237E),
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${pegawai.latitude!.toStringAsFixed(6)}, ${pegawai.longitude!.toStringAsFixed(6)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF1A237E),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: const Text('Hapus Pegawai'),
                            content: Text(
                              'Yakin ingin menghapus data "${pegawai.nama}"?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text(
                                  'Hapus',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true && context.mounted) {
                          try {
                            final service = PegawaiService();
                            if (pegawai.foto != null &&
                                pegawai.foto!.isNotEmpty) {
                              await service.deleteFoto(pegawai.foto!);
                            }
                            await service.delete(pegawai.id!);
                            if (context.mounted) {
                              Navigator.pop(context);
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal menghapus: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[400],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 2,
                      ),
                      icon: const Icon(Icons.delete_rounded),
                      label: const Text(
                        'Hapus Pegawai',
                        style: TextStyle(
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
        ],
      ),
    );
  }

  Widget _fotoFallback() {
    return Container(
      color: const Color(0xFF1A237E),
      child: const Icon(Icons.person_rounded, size: 80, color: Colors.white24),
    );
  }

  Widget _sectionCard({required String title, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A237E),
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool valueBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[500]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: valueColor ?? Colors.black87,
                    fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      indent: 46,
      endIndent: 16,
      color: Colors.grey[200],
    );
  }
}
