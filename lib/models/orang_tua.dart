class OrangTua {
  final int idOrtu;
  final String namaOrtu;
  final String alamat;
  final String noHp;

  OrangTua({
    required this.idOrtu,
    required this.namaOrtu,
    required this.alamat,
    required this.noHp,
  });

  factory OrangTua.fromJson(Map<String, dynamic> json) {
    return OrangTua(
      idOrtu: json['idOrtu'],
      namaOrtu: json['namaOrtu'] ?? '',
      alamat: json['alamat'] ?? '',
      noHp: json['noHp'] ?? '',
    );
  }
}