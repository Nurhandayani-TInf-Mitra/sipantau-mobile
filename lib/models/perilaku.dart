class Perilaku {
  final int idPerilaku;
  final String? nis;
  final String? namaSiswa;
  final String? namaGuru;
  final String jenis;
  final DateTime tanggal;
  final String? keterangan;

  Perilaku({
    required this.idPerilaku,
    this.nis,
    this.namaSiswa,
    this.namaGuru,
    required this.jenis,
    required this.tanggal,
    this.keterangan,
  });

  factory Perilaku.fromJson(Map<String, dynamic> json) {
    final siswa = json['siswa'] as Map<String, dynamic>?;
    final guru = json['guru'] as Map<String, dynamic>?;

    return Perilaku(
      idPerilaku: json['idPerilaku'] as int,
      nis: siswa?['nis']?.toString(),
      namaSiswa: siswa?['namaSiswa']?.toString(),
      namaGuru: guru?['namaGuru']?.toString(),
      jenis: json['jenis']?.toString() ?? '',
      tanggal: DateTime.parse(json['tanggal'].toString()),
      keterangan: json['keterangan']?.toString(),
    );
  }
}
