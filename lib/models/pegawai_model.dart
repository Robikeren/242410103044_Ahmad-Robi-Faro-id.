class Pegawai {
  final int? id;
  final String nama;
  final String posisi;
  final int gaji;
  final String? foto;
  final double? latitude;
  final double? longitude;
  final String? alamat;

  Pegawai({
    this.id,
    required this.nama,
    required this.posisi,
    required this.gaji,
    this.foto,
    this.latitude,
    this.longitude,
    this.alamat,
  });

  factory Pegawai.fromJson(Map<String, dynamic> json) {
    return Pegawai(
      id: json['id'],
      nama: json['nama'],
      posisi: json['posisi'],
      gaji: json['gaji'],
      foto: json['foto'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      alamat: json['alamat'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'posisi': posisi,
      'gaji': gaji,
      'foto': foto,
      'latitude': latitude,
      'longitude': longitude,
      'alamat': alamat,
    };
  }
}
