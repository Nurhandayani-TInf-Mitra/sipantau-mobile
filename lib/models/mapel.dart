class Mapel {
  final int idMapel;
  final String namaMapel;

  Mapel({
    required this.idMapel,
    required this.namaMapel,
  });

  factory Mapel.fromJson(Map<String, dynamic> json) {
    return Mapel(
      idMapel: json['idMapel'] is num
          ? (json['idMapel'] as num).toInt()
          : int.tryParse('${json['idMapel']}') ?? 0,
      namaMapel: json['namaMapel']?.toString() ?? '',
    );
  }
}
