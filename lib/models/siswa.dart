class Siswa {
  final String nis;
  final String namaSiswa;
  final String nisn;
  final String namaKelas;

  Siswa({
    required this.nis,
    required this.namaSiswa,
    required this.nisn,
    required this.namaKelas,
  });

  factory Siswa.fromJson(Map<String, dynamic> json) {
    return Siswa(
      nis: json['nis'] ?? '',
      namaSiswa: json['namaSiswa'] ?? '',
      nisn: json['nisn'] ?? '',
      namaKelas: json['kelas']?['namaKelas'] ?? '',
    );
  }
}