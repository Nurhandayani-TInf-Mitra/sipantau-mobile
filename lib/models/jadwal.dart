class Jadwal {
  final int idJadwal;
  final int idKelas;
  final String hari;
  final String jam;
  final String namaMapel;

  Jadwal({
    required this.idJadwal,
    required this.idKelas,
    required this.hari,
    required this.jam,
    required this.namaMapel,
  });

  factory Jadwal.fromJson(Map<String, dynamic> json) {
    final kelas = json['kelas'] is Map<String, dynamic>
        ? json['kelas'] as Map<String, dynamic>
        : <String, dynamic>{};

    final mapel = json['mapel'] is Map<String, dynamic>
        ? json['mapel'] as Map<String, dynamic>
        : <String, dynamic>{};

    return Jadwal(
      idJadwal: _toInt(json['idJadwal']),
      idKelas: _toInt(kelas['idKelas']),
      hari: json['hari']?.toString() ?? '',
      jam: json['jam']?.toString() ?? '',
      namaMapel: mapel['namaMapel']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}