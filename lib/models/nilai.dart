class Nilai {
  final int idNilai;
  final int? nilai;
  final String nis;
  final String namaSiswa;
  final String judulTugas;
  final String namaMapel;
  final String deadline;

  Nilai({
    required this.idNilai,
    required this.nilai,
    required this.nis,
    required this.namaSiswa,
    required this.judulTugas,
    required this.namaMapel,
    required this.deadline,
  });

  factory Nilai.fromJson(Map<String, dynamic> json) {
    final tugas = json['tugas'] is Map<String, dynamic>
        ? json['tugas'] as Map<String, dynamic>
        : <String, dynamic>{};

    final siswa = json['siswa'] is Map<String, dynamic>
        ? json['siswa'] as Map<String, dynamic>
        : <String, dynamic>{};

    final mapel = tugas['mapel'] is Map<String, dynamic>
        ? tugas['mapel'] as Map<String, dynamic>
        : <String, dynamic>{};

    return Nilai(
      idNilai: json['idNilai'] is num
          ? (json['idNilai'] as num).toInt()
          : int.tryParse('${json['idNilai']}') ?? 0,
      nilai: json['nilai'] is num
          ? (json['nilai'] as num).toInt()
          : int.tryParse('${json['nilai']}'),
      nis: siswa['nis']?.toString() ?? '',
      namaSiswa: siswa['namaSiswa']?.toString() ?? '',
      judulTugas: tugas['judulTugas']?.toString() ?? '',
      namaMapel: mapel['namaMapel']?.toString() ?? '',
      deadline: tugas['deadline']?.toString() ?? '',
    );
  }
}