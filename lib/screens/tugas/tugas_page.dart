import 'package:flutter/material.dart';

import '../../models/siswa.dart';
import '../../models/tugas.dart';
import '../../services/tugas_service.dart';

class TugasPage extends StatefulWidget {
  final Siswa siswa;

  const TugasPage({
    super.key,
    required this.siswa,
  });

  @override
  State<TugasPage> createState() => _TugasPageState();
}

class _TugasPageState extends State<TugasPage> {
  final TugasService _tugasService = TugasService();

  bool _isLoading = true;
  bool _showHistory = false;
  String? _errorMessage;
  List<Tugas> _daftarTugas = [];

  static const Color _pink = Color(0xFFF0CBEB);
  static const Color _background = Color(0xFFFFF8FD);
  static const Color _green = Color(0xFFB6FFAE);
  static const Color _yellow = Color(0xFFFFE58A);

  @override
  void initState() {
    super.initState();
    _loadTugas();
  }

  Future<void> _loadTugas() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final semuaTugas = await _tugasService.getTugas();

      if (!mounted) return;

      // Pertahankan filter berdasarkan kelas siswa terpilih.
      final tugasAnak = semuaTugas.where((tugas) {
        return tugas.namaKelas == widget.siswa.namaKelas &&
            tugas.namaKelas.isNotEmpty;
      }).toList();

      setState(() {
        _daftarTugas = tugasAnak;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  DateTime? _parseTanggal(String tanggal) {
    if (tanggal.isEmpty) return null;

    try {
      final bagian = tanggal.split('-');
      if (bagian.length != 3) return null;

      return DateTime(
        int.parse(bagian[0]),
        int.parse(bagian[1]),
        int.parse(bagian[2]),
      );
    } catch (_) {
      return null;
    }
  }

  String _formatTanggal(String tanggal) {
    final date = _parseTanggal(tanggal);
    if (date == null) return 'Tidak ditentukan';

    const namaBulan = [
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

    return '${date.day} ${namaBulan[date.month - 1]} ${date.year}';
  }

  bool _isOverdue(Tugas tugas) {
    final deadline = _parseTanggal(tugas.deadline);
    if (deadline == null) return true;

    final today = DateUtils.dateOnly(DateTime.now());

    // Deadline hari ini juga masuk riwayat.
    return !deadline.isAfter(today);
  }

  List<Tugas> get _tugasDitampilkan {
    final daftar = _daftarTugas.where((tugas) {
      return _showHistory ? _isOverdue(tugas) : !_isOverdue(tugas);
    }).toList();

    daftar.sort((a, b) {
      final tanggalA = _parseTanggal(a.deadline);
      final tanggalB = _parseTanggal(b.deadline);

      // Tanggal yang tidak valid diletakkan di urutan terakhir.
      if (tanggalA == null && tanggalB == null) return 0;
      if (tanggalA == null) return 1;
      if (tanggalB == null) return -1;

      // Riwayat: deadline terbaru lebih dahulu.
      // Belum lewat batas waktu: deadline terdekat lebih dahulu.
      if (_showHistory) {
        return tanggalB.compareTo(tanggalA);
      }

      return tanggalA.compareTo(tanggalB);
      
    });

    return daftar;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildIdentitasSiswa(),
            _buildJudulHalaman(),
            Expanded(
              child: _buildPanelTugas(),
            ),
          ],
        ),
      ),
    );
  }

  // Header: logo di kiri dan judul Tugas di sebelahnya.
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: _pink,
        border: Border(
          top: BorderSide(color: Colors.black, width: 1),
          bottom: BorderSide(color: Colors.black12),
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/sipantau-logo.png',
            width: 130,
            height: 130,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          const Text(
            'Tugas',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // Identitas siswa berada di bawah header, rata kanan.
  Widget _buildIdentitasSiswa() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 5, 12, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Icon(
            Icons.account_circle,
            size: 28,
            color: Colors.redAccent,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              '${widget.siswa.namaSiswa} - ${widget.siswa.namaKelas}',
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kotak judul berwarna ungu muda.
  Widget _buildJudulHalaman() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 3, 12, 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF2DFFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daftar Tugas Siswa',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'Cek dan pantau tugas anak Anda di sini.',
            style: TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }

  // Panel pink transparan yang membungkus kategori,
  // daftar tugas, dan navigasi bawah.
  Widget _buildPanelTugas() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 5),
      padding: const EdgeInsets.fromLTRB(5, 4, 5, 0),
      decoration: BoxDecoration(
        color: _pink.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildTombolKategori(),
          Expanded(
            child: _buildIsiTugas(),
          ),
          _buildNavigasiBawah(),
        ],
      ),
    );
  }

  Widget _buildTombolKategori() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          Expanded(
            child: _buildTombolKategoriItem(
              judul: 'Belum Lewat\nBatas Waktu',
              icon: Icons.access_time,
              aktif: !_showHistory,
              warnaAktif: _green,
              onTap: () {
                setState(() => _showHistory = false);
              },
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: _buildTombolKategoriItem(
              judul: 'Riwayat\nTugas',
              icon: Icons.hourglass_empty,
              aktif: _showHistory,
              warnaAktif: _yellow,
              onTap: () {
                setState(() => _showHistory = true);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTombolKategoriItem({
    required String judul,
    required IconData icon,
    required bool aktif,
    required Color warnaAktif,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 65,
      child: Material(
        color: aktif
          ? warnaAktif
          : Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: warnaAktif.withValues(
                  alpha: aktif ? 1.0 : 0.9,
                ),
                width: aktif ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: Colors.black87),
                const SizedBox(height: 1),
                Text(
                  judul,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 10,
                    height: 1.0,
                    fontWeight:
                      aktif ? FontWeight.w800 : FontWeight.w600,
                    color: aktif ? Colors.black : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIsiTugas() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 42,
                color: Colors.red,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _loadTugas,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final tugas = _tugasDitampilkan;

    if (tugas.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadTugas,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 65),
            Icon(
              _showHistory
                  ? Icons.history
                  : Icons.assignment_outlined,
              size: 48,
              color: Colors.black38,
            ),
            const SizedBox(height: 12),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  _showHistory
                      ? 'Belum ada riwayat tugas.'
                      : 'Tidak ada tugas dengan deadline mulai besok.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Tarik ke bawah untuk memuat ulang.',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTugas,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
        itemCount: tugas.length,
        itemBuilder: (context, index) {
          return _buildKartuTugas(tugas[index]);
        },
      ),
    );
  }

  // Kartu tugas putih seperti rancangan.
  Widget _buildKartuTugas(Tugas tugas) {
    final lewatDeadline = _isOverdue(tugas);

    return Card(
      margin: const EdgeInsets.only(bottom: 5),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tugas.namaMapel.trim().isEmpty
                  ? 'Mata Pelajaran Tidak Diketahui'
                  : tugas.namaMapel.trim(),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            _buildBarisInformasi(
              'Judul Tugas',
              tugas.judulTugas.trim().isEmpty
                  ? 'Tanpa judul'
                  : tugas.judulTugas.trim(),
            ),
            _buildBarisInformasi(
              'Deskripsi Tugas',
              tugas.deskripsi.trim().isEmpty
                  ? 'Tidak ada deskripsi'
                  : tugas.deskripsi.trim(),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Batas Waktu : ',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: Text(
                    _formatTanggal(tugas.deadline),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: lewatDeadline
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                    ),
                  ),
                ),
              ],
            ),
            if (_showHistory) ...[
              const SizedBox(height: 3),
              Text(
                'Lewat Batas Waktu',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBarisInformasi(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 98,
            child: Text(
              label,
              style: const TextStyle(fontSize: 10.5),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(fontSize: 10.5),
          ),
          Expanded(
            child: Text(
              isi,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  
Widget _buildNavigasiBawah() {
  return Material(
    color: const Color(0xFFF0CBEB),
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: () {
        Navigator.of(context).pop();
      },
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home,
              size: 20,
              color: Colors.black,
            ),
            SizedBox(height: 1),
            Text(
              'Beranda',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}