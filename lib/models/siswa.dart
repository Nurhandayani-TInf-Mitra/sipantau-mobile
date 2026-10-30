class Siswa {
  final String nis;
  final String namaSiswa;
  final String nisn;
  final String namaKelas;
  final int? idKelas;

  Siswa({
    required this.nis,
    required this.namaSiswa,
    required this.nisn,
    required this.namaKelas,
    this.idKelas,
  });

  factory Siswa.fromJson(Map<String, dynamic> json) {
    final kelas = json['kelas']as Map<String, dynamic>?;
    
    return Siswa(
      nis: json['nis'] ?? '',
      namaSiswa: json['namaSiswa'] ?? '',
      nisn: json['nisn'] ?? '',
      namaKelas: kelas?['namaKelas']?.toString() ?? '',
      idKelas: kelas?['idKelas'] is num
          ? (kelas!['idKelas'] as num).toInt()
          : int.tryParse('${kelas?['idKelas']}'),
    );
  }
}