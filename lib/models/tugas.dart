class Tugas {
  final int idTugas;
  final String judulTugas;
  final String deskripsi;
  final String deadline;
  final String namaMapel;
  final String namaKelas;

  Tugas({
    required this.idTugas,
    required this.judulTugas,
    required this.deskripsi,
    required this.deadline,
    required this.namaMapel,
    required this.namaKelas,
  });

  factory Tugas.fromJson(Map<String, dynamic> json) {
    final mapel = json['mapel'] as Map<String, dynamic>?;
    final kelas = json['kelas'] as Map<String, dynamic>?;

    return Tugas(
      idTugas: json['idTugas'] is num
          ? (json['idTugas'] as num).toInt()
          : int.tryParse('${json['idTugas']}') ?? 0,
      judulTugas: json['judulTugas']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      deadline: json['deadline']?.toString() ?? '',
      namaMapel: mapel?['namaMapel']?.toString() ?? '',
      namaKelas: kelas?['namaKelas']?.toString() ?? '',
    );
  }
}
