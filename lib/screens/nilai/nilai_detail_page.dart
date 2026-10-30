import 'package:flutter/material.dart';

import '../../models/mapel.dart';
import '../../models/nilai_tugas.dart';
import '../../models/siswa.dart';
import '../../services/nilai_service.dart';

class NilaiDetailPage extends StatefulWidget {
  final Siswa siswa;
  final Mapel mapel;

  const NilaiDetailPage({
    super.key,
    required this.siswa,
    required this.mapel,
  });

  @override
  State<NilaiDetailPage> createState() => _NilaiDetailPageState();
}

class _NilaiDetailPageState extends State<NilaiDetailPage> {
  final NilaiService _nilaiService = NilaiService();

  static const Color _pink = Color(0xFFF0CBEB);
  static const Color _background = Color(0xFFFFF8FD);

  bool _isLoading = true;
  String? _errorMessage;
  List<NilaiTugas> _daftarNilai = [];

  @override
  void initState() {
    super.initState();
    _loadNilai();
  }

  Future<void> _loadNilai() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _nilaiService.getNilaiTugas(
        idMapel: widget.mapel.idMapel,
        nis: widget.siswa.nis,
      );

      if (!mounted) return;

      setState(() {
        _daftarNilai = data;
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

  String _formatTanggal(String tanggal) {
    if (tanggal.isEmpty) return '-';

    final date = DateTime.tryParse(tanggal);
    if (date == null) return '-';

    const bulan = [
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

    return '${date.day} ${bulan[date.month - 1]} ${date.year}';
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
            _buildJudul(),
            Expanded(child: _buildIsi()),
            _buildNavigasiBawah(),
          ],
        ),
      ),
    );
  }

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
            width: 100,
            height: 65,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Nilai',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Kembali',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
        ],
      ),
    );
  }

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

  Widget _buildJudul() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 3, 12, 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2DFFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.mapel.namaMapel,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Daftar tugas dan nilai siswa.',
            style: TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildIsi() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 42, color: Colors.red),
              const SizedBox(height: 10),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _loadNilai,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_daftarNilai.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadNilai,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 80),
            Icon(Icons.assignment_outlined, size: 48, color: Colors.black38),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Belum ada tugas untuk mata pelajaran ini.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNilai,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
        itemCount: _daftarNilai.length,
        itemBuilder: (context, index) {
          final tugas = _daftarNilai[index];
          return _buildKartuNilai(tugas);
        },
      ),
    );
  }

  Widget _buildKartuNilai(NilaiTugas tugas) {
    final judul = tugas.judulTugas.trim().isEmpty
        ? 'Tanpa judul'
        : tugas.judulTugas.trim();

    final deskripsi = tugas.deskripsi.trim().isEmpty
        ? 'Tidak ada deskripsi'
        : tugas.deskripsi.trim();

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: _pink.withValues(alpha: 0.8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judul,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            _baris('Deskripsi Tugas', deskripsi),
            _baris('Deadline', _formatTanggal(tugas.deadline)),
            _baris(
              'Nilai',
              tugas.nilai?.toString() ?? '-',
              tebal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _baris(
    String label,
    String isi, {
    bool tebal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11),
            ),
          ),
          const Text(': ', style: TextStyle(fontSize: 11)),
          Expanded(
            child: Text(
              isi,
              style: TextStyle(
                fontSize: 11,
                fontWeight: tebal ? FontWeight.w800 : FontWeight.normal,
                color: tebal ? Colors.black87 : Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigasiBawah() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 5),
      child: Material(
        color: _pink,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          borderRadius: BorderRadius.circular(22),
          child: const SizedBox(
            height: 48,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.home, size: 20, color: Colors.black),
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
      ),
    );
  }
}
