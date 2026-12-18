class AiAnalisis {
  final String nis;
  final String namaSiswa;
  final String tanggalMulai;
  final String tanggalAkhir;
  final List<String> hariAktif;
  final double? nilaiAkademik;
  final double? nilaiKehadiran;
  final double? nilaiPerilaku;
  final double nilaiAkhir;
  final String kategoriPengawasan;
  final bool menggunakanNilaiTerakhir;
  final bool menggunakanPerilaku;
  final String? keteranganAkademik;
  final String? keteranganPerilaku;

  AiAnalisis({
    required this.nis,
    required this.namaSiswa,
    required this.tanggalMulai,
    required this.tanggalAkhir,
    required this.hariAktif,
    required this.nilaiAkademik,
    required this.nilaiKehadiran,
    required this.nilaiPerilaku,
    required this.nilaiAkhir,
    required this.kategoriPengawasan,
    required this.menggunakanNilaiTerakhir,
    required this.menggunakanPerilaku,
    this.keteranganAkademik,
    this.keteranganPerilaku,
  });

  factory AiAnalisis.fromJson(Map<String, dynamic> json) {
    double? toDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    return AiAnalisis(
      nis: json['nis']?.toString() ?? '',
      namaSiswa: json['namaSiswa']?.toString() ?? '',
      tanggalMulai: json['tanggalMulai']?.toString() ?? '',
      tanggalAkhir: json['tanggalAkhir']?.toString() ?? '',
      hariAktif: (json['hariAktif'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      nilaiAkademik: toDouble(json['nilaiAkademik']),
      nilaiKehadiran: toDouble(json['nilaiKehadiran']),
      nilaiPerilaku: toDouble(json['nilaiPerilaku']),
      nilaiAkhir: toDouble(json['nilaiAkhir']) ?? 0,
      kategoriPengawasan:
          json['kategoriPengawasan']?.toString() ?? '',
      menggunakanNilaiTerakhir:
          json['menggunakanNilaiTerakhir'] == true,
      menggunakanPerilaku: json['menggunakanPerilaku'] == true,
      keteranganAkademik: json['keteranganAkademik']?.toString(),
      keteranganPerilaku: json['keteranganPerilaku']?.toString(),
    );
  }

  String get labelPendampingan {
    switch (kategoriPengawasan) {
      case 'Cukup':
        return 'Pendampingan Rutin';
      case 'Sedang':
        return 'Pendampingan Lebih';
      case 'Lebih Ketat':
        return 'Pendampingan Intensif';
      default:
        return kategoriPengawasan.isEmpty
            ? 'Belum tersedia'
            : kategoriPengawasan;
    }
  }
}
