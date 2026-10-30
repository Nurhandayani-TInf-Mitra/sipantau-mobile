import 'package:flutter/material.dart';

import '../../models/absensi.dart';
import '../../models/jadwal.dart';
import '../../models/siswa.dart';
import '../../services/absensi_service.dart';
import '../../services/jadwal_service.dart';

class AbsensiPage extends StatefulWidget {
  final Siswa siswa;

  const AbsensiPage({
    super.key,
    required this.siswa,
  });

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  static const Color _background = Color(0xFFFFF8FD);
  static const Color _pink = Color(0xFFF0CBEB);
  static const Color _purple = Color(0xFFF2DFFF);

  final AbsensiService _absensiService = AbsensiService();
  final JadwalService _jadwalService = JadwalService();

  late Future<_DataAbsensi> _futureData;
  String? _filterRiwayat;

  @override
  void initState() {
    super.initState();
    _futureData = _muatData();
  }

  // Mengambil data absensi dan jadwal dari API.
  Future<_DataAbsensi> _muatData() async {
    final hasil = await Future.wait([
      _absensiService.getAbsensi(),
      _jadwalService.getJadwal(),
    ]);

    return _DataAbsensi(
      absensi: hasil[0] as List<Absensi>,
      jadwal: hasil[1] as List<Jadwal>,
    );
  }

  // Memuat ulang data.
  Future<void> _muatUlang() async {
    final futureBaru = _muatData();

    setState(() {
      _futureData = futureBaru;
    });

    try {
      await futureBaru;
    } catch (_) {
      // Kesalahan akan ditampilkan oleh FutureBuilder.
    }
  }

  // Mengubah angka hari menjadi nama hari.
  String _namaHari(DateTime tanggal) {
    const daftarHari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    return daftarHari[tanggal.weekday - 1];
  }

  // Format tanggal untuk ditampilkan.
  String _formatTanggal(String tanggal) {
    final parsed = DateTime.tryParse(tanggal);

    if (parsed == null) return tanggal;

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

    return '${parsed.day} ${daftarBulan[parsed.month - 1]} ${parsed.year}';
  }

  String _statusNormal(String status) {
    return status.trim().toLowerCase();
  }

  // Hanya status Alpa, Izin, dan Sakit yang termasuk ketidakhadiran.
  bool _tidakHadir(Absensi absensi) {
    const statusTidakHadir = ['alpa', 'izin', 'sakit'];

    return statusTidakHadir.contains(_statusNormal(absensi.status));
  }

  Color _warnaStatus(String status) {
    switch (_statusNormal(status)) {
      case 'sakit':
        return Colors.orange;
      case 'izin':
        return Colors.blue;
      case 'alpa':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _ikonStatus(String status) {
    switch (_statusNormal(status)) {
      case 'sakit':
        return Icons.medical_services_outlined;
      case 'izin':
        return Icons.assignment_turned_in_outlined;
      case 'alpa':
        return Icons.event_busy_outlined;
      default:
        return Icons.info_outline;
    }
  }

  // Mengambil absensi milik siswa yang sedang dipilih.
  List<Absensi> _filterAbsensi(List<Absensi> semuaAbsensi) {
    final hasil = semuaAbsensi
        .where((item) => item.nis == widget.siswa.nis)
        .toList();

    hasil.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return hasil;
  }

  // Mengambil jadwal berdasarkan kelas siswa.
  List<Jadwal> _filterJadwal(List<Jadwal> semuaJadwal) {
    return semuaJadwal
        .where((item) => item.idKelas == widget.siswa.idKelas)
        .toList();
  }

  // Mengelompokkan dan menghitung riwayat ketidakhadiran.
  List<_TanggalAbsensi> _olahRiwayat(
    List<Absensi> semuaAbsensi,
    List<Jadwal> semuaJadwal,
  ) {
    final absensiSiswa = _filterAbsensi(semuaAbsensi);
    final jadwalKelas = _filterJadwal(semuaJadwal);

    final Map<String, List<Absensi>> kelompok = {};

    // Mengelompokkan absensi berdasarkan tanggal.
    for (final item in absensiSiswa) {
      if (_tidakHadir(item)) {
        kelompok.putIfAbsent(item.tanggal, () => []);
        kelompok[item.tanggal]!.add(item);
      }
    }

    final List<_TanggalAbsensi> hasil = [];

    for (final entry in kelompok.entries) {
      final tanggal = DateTime.tryParse(entry.key);

      if (tanggal == null) continue;

      final namaHari = _namaHari(tanggal);

      // Mengambil seluruh jadwal kelas pada hari tersebut.
      final jadwalHari = jadwalKelas
          .where(
            (item) =>
                item.hari.toLowerCase() == namaHari.toLowerCase(),
          )
          .toList();

      // Mengambil seluruh catatan absensi pada tanggal tersebut.
      final absensiTanggal = absensiSiswa
          .where((item) => item.tanggal == entry.key)
          .toList();

      // Memetakan catatan absensi berdasarkan ID jadwal.
      final Map<int, Absensi> absensiPerJadwal = {};

      for (final item in absensiTanggal) {
        absensiPerJadwal[item.idJadwal] = item;
      }

      // Data lengkap jika seluruh jadwal memiliki catatan absensi.
      final bool jadwalTersedia = jadwalHari.isNotEmpty;

      final bool dataLengkap = jadwalTersedia &&
          jadwalHari.every(
            (item) => absensiPerJadwal.containsKey(item.idJadwal),
          );

      // Rincian hanya menampilkan jadwal dengan status ketidakhadiran.
      final List<Absensi> rincianTidakHadir = absensiTanggal
          .where(
            (item) =>
                _tidakHadir(item) &&
                jadwalHari.any(
                  (jadwal) => jadwal.idJadwal == item.idJadwal,
                ),
          )
          .toList();

      rincianTidakHadir.sort((a, b) => a.jam.compareTo(b.jam));

      int jumlahHadir = 0;
      int jumlahTidakHadir = 0;

      if (dataLengkap) {
        for (final jadwal in jadwalHari) {
          final item = absensiPerJadwal[jadwal.idJadwal]!;

          if (_statusNormal(item.status) == 'hadir') {
            jumlahHadir++;
          } else if (_tidakHadir(item)) {
            jumlahTidakHadir++;
          }
        }
      }

      // Seluruh jadwal tercatat dan semuanya tidak hadir.
      final bool tidakHadirPenuh =
          dataLengkap &&
          jumlahTidakHadir == jadwalHari.length;

      // Seluruh jadwal tercatat dengan kombinasi Hadir dan tidak hadir.
      final bool tidakHadirSebagian =
          dataLengkap &&
          jumlahHadir > 0 &&
          jumlahTidakHadir > 0;

      hasil.add(
        _TanggalAbsensi(
          tanggal: entry.key,
          rincian: rincianTidakHadir,
          dataLengkap: dataLengkap,
          tidakHadirPenuh: tidakHadirPenuh,
          tidakHadirSebagian: tidakHadirSebagian,
          jumlahJamTidakHadir:
              tidakHadirSebagian ? jumlahTidakHadir : 0,
        ),
      );
    }

    hasil.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return hasil;
  }

  // Menghitung total hari tidak hadir penuh.
  int _hitungHariTidakHadir(List<_TanggalAbsensi> riwayat) {
    return riwayat
        .where((item) => item.tidakHadirPenuh)
        .length;
  }

  // Menghitung total jam pelajaran tidak hadir sebagian.
  int _hitungJamTidakHadir(List<_TanggalAbsensi> riwayat) {
    return riwayat.fold(
      0,
      (total, item) => total + item.jumlahJamTidakHadir,
    );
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
              'Absensi',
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

  // Ringkasan ketidakhadiran.
  Widget _buildRingkasan(List<_TanggalAbsensi> riwayat) {
    final totalHari = _hitungHariTidakHadir(riwayat);
    final totalJam = _hitungJamTidakHadir(riwayat);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Ketidakhadiran',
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
                  ikon: Icons.calendar_month_outlined,
                  judul: 'Hari Tidak Hadir Penuh',
                  jumlah: totalHari,
                  satuan: 'hari',
                  terpilih: _filterRiwayat == 'penuh',
                  onTap: () => _pilihRiwayat('penuh'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildItemRingkasan(
                  ikon: Icons.menu_book_outlined,
                  judul: 'Jam Pelajaran Tidak Hadir',
                  jumlah: totalJam,
                  satuan: 'jam',
                  terpilih: _filterRiwayat == 'sebagian',
                  onTap: () => _pilihRiwayat('sebagian'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '* Data yang belum lengkap tidak dimasukkan ke dalam ringkasan.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // Kartu ringkasan yang dapat dipilih untuk memfilter riwayat.
  Widget _buildItemRingkasan({
    required IconData ikon,
    required String judul,
    required int jumlah,
    required String satuan,
    required bool terpilih,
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
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(ikon, size: 25, color: Colors.black87),
                  const SizedBox(width: 9),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$jumlah',
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              satuan,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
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

  // Daftar riwayat ketidakhadiran per tanggal.
  Widget _buildRiwayatPerTanggal(List<_TanggalAbsensi> riwayat) {
    if (riwayat.isEmpty) {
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
              Icons.event_available_outlined,
              size: 42,
              color: Colors.black38,
            ),
            SizedBox(height: 10),
            Text(
              'Belum ada riwayat ketidakhadiran.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: riwayat.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = riwayat[index];

        String keterangan;
        Color warna;

        if (!item.dataLengkap) {
          keterangan = 'Data absensi belum lengkap';
          warna = Colors.orange;
        } else if (item.tidakHadirPenuh) {
          keterangan = 'Tidak hadir penuh';
          warna = Colors.red;
        } else if (item.tidakHadirSebagian) {
          keterangan =
              '${item.jumlahJamTidakHadir} jam pelajaran tidak hadir';
          warna = Colors.blue;
        } else {
          keterangan = 'Ketidakhadiran tercatat';
          warna = Colors.grey;
        }

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () => _tampilkanRincian(item),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: _pink),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _purple,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.calendar_today_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatTanggal(item.tanggal),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          keterangan,
                          style: TextStyle(
                            color: warna,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (!item.dataLengkap) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${item.rincian.length} catatan ketidakhadiran tercatat',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Menampilkan rincian ketidakhadiran saat tanggal dipilih.
  void _tampilkanRincian(_TanggalAbsensi item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          decoration: const BoxDecoration(
            color: _background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Rincian Ketidakhadiran',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatTanggal(item.tanggal),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    if (!item.dataLengkap) ...[
                      const SizedBox(height: 10),
                      const Text(
                        'Data absensi pada tanggal ini belum lengkap. '
                        'Catatan berikut belum dimasukkan ke ringkasan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.deepOrange,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: item.rincian.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Tidak ada rincian jadwal yang dapat ditampilkan.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: item.rincian.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final absensi = item.rincian[index];
                          final warna = _warnaStatus(absensi.status);

                          return Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: _pink),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  _ikonStatus(absensi.status),
                                  color: warna,
                                  size: 23,
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        absensi.namaMapel.isEmpty
                                            ? 'Mata pelajaran tidak tersedia'
                                            : absensi.namaMapel,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        'Jam: ${absensi.jam}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        'Status: ${absensi.status}',
                                        style: TextStyle(
                                          color: warna,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (absensi.keterangan.isNotEmpty) ...[
                                        const SizedBox(height: 5),
                                        Text(
                                          'Keterangan: ${absensi.keterangan}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: SizedBox(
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
              ),
            ],
          ),
        );
      },
    );
  }

  // Memilih kategori riwayat; ketuk kembali untuk menghapus filter.
  void _pilihRiwayat(String kategori) {
    setState(() {
      _filterRiwayat = _filterRiwayat == kategori ? null : kategori;
    });
  }

  // Petunjuk sebelum pengguna memilih salah satu kartu ringkasan.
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
            'Pilih kategori ketidakhadiran',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 5),
          Text(
            'Ketuk kartu Hari Tidak Hadir Penuh atau Jam Pelajaran Tidak Hadir '
            'untuk melihat riwayat sesuai kategori.',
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
  Widget _buildKonten(_DataAbsensi data) {
    final semuaRiwayat = _olahRiwayat(data.absensi, data.jadwal);

    // Riwayat hanya menampilkan kategori yang dipilih.
    // Tanggal dengan data belum lengkap tidak masuk ke kedua kategori.
    final List<_TanggalAbsensi> riwayatTerpilih;

    if (_filterRiwayat == 'penuh') {
      riwayatTerpilih = semuaRiwayat
          .where((item) => item.dataLengkap && item.tidakHadirPenuh)
          .toList();
    } else if (_filterRiwayat == 'sebagian') {
      riwayatTerpilih = semuaRiwayat
          .where((item) => item.dataLengkap && item.tidakHadirSebagian)
          .toList();
    } else {
      riwayatTerpilih = [];
    }

    return RefreshIndicator(
      onRefresh: _muatUlang,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildIdentitasSiswa(),
          _buildRingkasan(semuaRiwayat),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              'Riwayat Ketidakhadiran',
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
              child: FutureBuilder<_DataAbsensi>(
                future: _futureData,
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
                              'Gagal memuat data absensi dan jadwal.',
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

      // Navigasi tetap berada di bawah dan tidak ikut scroll.
      bottomNavigationBar: SafeArea(
        top: false,
        child: _buildNavigasiBawah(),
      ),
    );
  }
}

// Menampung data absensi dan jadwal.
class _DataAbsensi {
  final List<Absensi> absensi;
  final List<Jadwal> jadwal;

  _DataAbsensi({
    required this.absensi,
    required this.jadwal,
  });
}

// Menampung hasil pengelompokan absensi per tanggal.
class _TanggalAbsensi {
  final String tanggal;
  final List<Absensi> rincian;
  final bool dataLengkap;
  final bool tidakHadirPenuh;
  final bool tidakHadirSebagian;
  final int jumlahJamTidakHadir;

  _TanggalAbsensi({
    required this.tanggal,
    required this.rincian,
    required this.dataLengkap,
    required this.tidakHadirPenuh,
    required this.tidakHadirSebagian,
    required this.jumlahJamTidakHadir,
  });
}
