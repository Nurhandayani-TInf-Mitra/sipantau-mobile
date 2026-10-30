class Absensi {
  final int idAbsen;
  final int idJadwal;
  final String nis;
  final String tanggal;
  final String status;
  final String keterangan;
  final String namaMapel;
  final String hari;
  final String jam;

  Absensi({
    required this.idAbsen,
    required this.idJadwal,
    required this.nis,
    required this.tanggal,
    required this.status,
    required this.keterangan,
    required this.namaMapel,
    required this.hari,
    required this.jam,
  });

  factory Absensi.fromJson(Map<String, dynamic> json) {
    final siswa = json['siswa'] is Map<String, dynamic>
        ? json['siswa'] as Map<String, dynamic>
        : <String, dynamic>{};

    final jadwal = json['jadwal'] is Map<String, dynamic>
        ? json['jadwal'] as Map<String, dynamic>
        : <String, dynamic>{};

    final mapel = jadwal['mapel'] is Map<String, dynamic>
        ? jadwal['mapel'] as Map<String, dynamic>
        : <String, dynamic>{};

    return Absensi(
      idAbsen: _toInt(json['idAbsen']),
      idJadwal: _toInt(jadwal['idJadwal']),
      nis: siswa['nis']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      keterangan: json['keterangan']?.toString() ?? '',
      namaMapel: mapel['namaMapel']?.toString() ?? '',
      hari: jadwal['hari']?.toString() ?? '',
      jam: jadwal['jam']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}