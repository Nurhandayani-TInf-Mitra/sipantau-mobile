import 'package:flutter/material.dart';

import '../../models/perilaku.dart';
import '../../models/siswa.dart';
import '../../services/perilaku_service.dart';

class PerilakuPage extends StatefulWidget {
  final Siswa siswa;

  const PerilakuPage({
    super.key,
    required this.siswa,
  });

  @override
  State<PerilakuPage> createState() => _PerilakuPageState();
}

class _PerilakuPageState extends State<PerilakuPage> {
  static const Color _background = Color(0xFFFFF8FD);
  static const Color _pink = Color(0xFFF0CBEB);
  static const Color _purple = Color(0xFFF2DFFF);

  final PerilakuService _perilakuService = PerilakuService();

  late Future<List<Perilaku>> _futurePerilaku;
  String? _filterRiwayat;

  @override
  void initState() {
    super.initState();
    _futurePerilaku = _muatData();
  }

  // Mengambil data perilaku dari API.
  Future<List<Perilaku>> _muatData() {
    return _perilakuService.getPerilaku();
  }

  // Memuat ulang data.
  Future<void> _muatUlang() async {
    final futureBaru = _muatData();

    setState(() {
      _futurePerilaku = futureBaru;
    });

    try {
      await futureBaru;
    } catch (_) {
      // Kesalahan ditampilkan oleh FutureBuilder.
    }
  }

  // Format tanggal untuk ditampilkan.
  String _formatTanggal(DateTime tanggal) {
    const daftarBulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${tanggal.day} ${daftarBulan[tanggal.month - 1]} ${tanggal.year}';
  }

  // Mengubah jenis perilaku menjadi format normal.
  String _jenisNormal(String jenis) {
    return jenis.trim().toLowerCase();
  }

  bool _isPrestasi(Perilaku item) {
    return _jenisNormal(item.jenis) == 'prestasi';
  }

  bool _isPelanggaran(Perilaku item) {
    return _jenisNormal(item.jenis) == 'pelanggaran';
  }

  // Mengambil catatan milik siswa yang sedang dipilih.
  List<Perilaku> _filterPerilaku(List<Perilaku> semuaPerilaku) {
    final hasil = semuaPerilaku
        .where((item) => item.nis == widget.siswa.nis)
        .toList();

    hasil.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return hasil;
  }

  // Menghitung jumlah prestasi dan pelanggaran.
  int _hitungJumlah(
    List<Perilaku> data,
    bool Function(Perilaku) kondisi,
  ) {
    return data.where(kondisi).length;
  }

  // Mengelompokkan catatan berdasarkan tanggal.
  Map<String, List<Perilaku>> _kelompokkanPerTanggal(
    List<Perilaku> data,
  ) {
    final Map<String, List<Perilaku>> kelompok = {};

    for (final item in data) {
      final tanggal =
          '${item.tanggal.year.toString().padLeft(4, '0')}-'
          '${item.tanggal.month.toString().padLeft(2, '0')}-'
          '${item.tanggal.day.toString().padLeft(2, '0')}';

      kelompok.putIfAbsent(tanggal, () => []);
      kelompok[tanggal]!.add(item);
    }

    return kelompok;
  }

  // Header halaman.
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 2),
      decoration: const BoxDecoration(
        color: _pink,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/sipantau-logo.png',
            width: 100,
            height: 100,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Perilaku',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          IconButton(
            onPressed: _muatUlang,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
    );
  }

  // Identitas siswa.
  Widget _buildIdentitasSiswa() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _pink),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 23,
            backgroundColor: _purple,
            child: Icon(
              Icons.person,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.siswa.namaSiswa,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'NIS: ${widget.siswa.nis}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Ringkasan perilaku.
  Widget _buildRingkasan(List<Perilaku> data) {
    final totalPrestasi = _hitungJumlah(data, _isPrestasi);
    final totalPelanggaran = _hitungJumlah(data, _isPelanggaran);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Perilaku',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildItemRingkasan(
                  ikon: Icons.emoji_events_outlined,
                  judul: 'Prestasi',
                  jumlah: totalPrestasi,
                  terpilih: _filterRiwayat == 'prestasi',
                  warnaIkon: Colors.orange,
                  onTap: () => _pilihRiwayat('prestasi'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildItemRingkasan(
                  ikon: Icons.warning_amber_outlined,
                  judul: 'Pelanggaran',
                  jumlah: totalPelanggaran,
                  terpilih: _filterRiwayat == 'pelanggaran',
                  warnaIkon: Colors.red,
                  onTap: () => _pilihRiwayat('pelanggaran'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Kartu ringkasan yang dapat dipilih.
  Widget _buildItemRingkasan({
    required IconData ikon,
    required String judul,
    required int jumlah,
    required bool terpilih,
    required Color warnaIkon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: terpilih ? const Color(0xFFE8C8F5) : _purple,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: terpilih ? Colors.deepPurple : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(ikon, size: 25, color: warnaIkon),
                  const SizedBox(width: 9),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$jumlah catatan',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                terpilih
                    ? 'Ketuk untuk menutup filter'
                    : 'Ketuk untuk melihat riwayat',
                style: const TextStyle(
                  fontSize: 9,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Memilih kategori riwayat.
  void _pilihRiwayat(String kategori) {
    setState(() {
      _filterRiwayat =
          _filterRiwayat == kategori ? null : kategori;
    });
  }

  // Petunjuk sebelum kategori dipilih.
  Widget _buildPetunjukPilihKategori() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _pink),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.touch_app_outlined,
            size: 38,
            color: Colors.black45,
          ),
          SizedBox(height: 10),
          Text(
            'Pilih kategori perilaku',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 5),
          Text(
            'Ketuk kartu Prestasi atau Pelanggaran '
            'untuk melihat riwayat perilaku siswa.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Daftar riwayat perilaku.
  Widget _buildRiwayatPerTanggal(List<Perilaku> data) {
    if (data.isEmpty) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.event_note_outlined,
              size: 42,
              color: Colors.black38,
            ),
            SizedBox(height: 10),
            Text(
              'Belum ada riwayat pada kategori ini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      );
    }

    final kelompok = _kelompokkanPerTanggal(data);
    final tanggalList = kelompok.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: tanggalList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final tanggal = tanggalList[index];
        final daftarPerilaku = kelompok[tanggal]!;

        final parsedTanggal = DateTime.parse(tanggal);

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _pink),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 19,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTanggal(parsedTanggal),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${daftarPerilaku.length} catatan',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ...daftarPerilaku.map(
                (item) => _buildItemRiwayat(item),
              ),
            ],
          ),
        );
      },
    );
  }

  // Tampilan setiap catatan perilaku.
  Widget _buildItemRiwayat(Perilaku item) {
    final bool prestasi = _isPrestasi(item);
    final Color warna = prestasi ? Colors.orange : Colors.red;
    final IconData ikon = prestasi
        ? Icons.emoji_events_outlined
        : Icons.warning_amber_outlined;

    return InkWell(
      onTap: () => _tampilkanDetail(item),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: warna.withValues(alpha: 0.12),
              child: Icon(ikon, color: warna, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.jenis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: warna,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.keterangan?.trim().isNotEmpty == true
                        ? item.keterangan!
                        : 'Tidak ada keterangan.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Guru: ${item.namaGuru?.isNotEmpty == true ? item.namaGuru : '-'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.chevron_right,
              color: Colors.black45,
            ),
          ],
        ),
      ),
    );
  }

  // Menampilkan detail catatan perilaku.
  void _tampilkanDetail(Perilaku item) {
    final bool prestasi = _isPrestasi(item);
    final Color warna = prestasi ? Colors.orange : Colors.red;
    final IconData ikon = prestasi
        ? Icons.emoji_events_outlined
        : Icons.warning_amber_outlined;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          decoration: const BoxDecoration(
            color: _background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Detail Perilaku',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _pink),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(ikon, color: warna, size: 24),
                          const SizedBox(width: 9),
                          Text(
                            item.jenis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: warna,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _buildBarisDetail(
                        'Tanggal',
                        _formatTanggal(item.tanggal),
                      ),
                      const SizedBox(height: 12),
                      _buildBarisDetail(
                        'Nama Guru',
                        item.namaGuru?.isNotEmpty == true
                            ? item.namaGuru!
                            : '-',
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Keterangan',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.keterangan?.trim().isNotEmpty == true
                            ? item.keterangan!
                            : 'Tidak ada keterangan.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pink,
                      foregroundColor: Colors.black87,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBarisDetail(String label, String nilai) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          nilai,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Navigasi bawah.
  Widget _buildNavigasiBawah() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: _pink,
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.pop(context);
        },
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_outlined, size: 21),
            SizedBox(width: 8),
            Text(
              'Beranda',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Konten utama halaman.
  Widget _buildKonten(List<Perilaku> semuaPerilaku) {
    final dataSiswa = _filterPerilaku(semuaPerilaku);

    final List<Perilaku> riwayatTerpilih;

    if (_filterRiwayat == 'prestasi') {
      riwayatTerpilih = dataSiswa.where(_isPrestasi).toList();
    } else if (_filterRiwayat == 'pelanggaran') {
      riwayatTerpilih = dataSiswa.where(_isPelanggaran).toList();
    } else {
      riwayatTerpilih = [];
    }

    return RefreshIndicator(
      onRefresh: _muatUlang,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildIdentitasSiswa(),
          _buildRingkasan(dataSiswa),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              'Riwayat Perilaku',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (_filterRiwayat == null)
            _buildPetunjukPilihKategori()
          else
            _buildRiwayatPerTanggal(riwayatTerpilih),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: FutureBuilder<List<Perilaku>>(
                future: _futurePerilaku,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 42,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Gagal memuat data perilaku.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              snapshot.error.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _muatUlang,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: Text('Data tidak tersedia.'),
                    );
                  }

                  return _buildKonten(snapshot.data!);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: _buildNavigasiBawah(),
      ),
    );
  }
}
