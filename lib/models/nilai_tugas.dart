class NilaiTugas {
  final int idTugas;
  final String judulTugas;
  final String deskripsi;
  final String deadline;
  final int? nilai;

  NilaiTugas({
    required this.idTugas,
    required this.judulTugas,
    required this.deskripsi,
    required this.deadline,
    this.nilai,
  });

  factory NilaiTugas.fromJson(Map<String, dynamic> json) {
    return NilaiTugas(
      idTugas: json['idTugas'] is num
          ? (json['idTugas'] as num).toInt()
          : int.tryParse('${json['idTugas']}') ?? 0,
      judulTugas: json['judulTugas']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      deadline: json['deadline']?.toString() ?? '',
      nilai: json['nilai'] == null
          ? null
          : json['nilai'] is num
              ? (json['nilai'] as num).toInt()
              : int.tryParse('${json['nilai']}'),
    );
  }
}
