import 'package:flutter/material.dart';

import '../../models/mapel.dart';
import '../../models/siswa.dart';
import '../../services/nilai_service.dart';
import 'nilai_detail_page.dart';

class NilaiPage extends StatefulWidget {
  final Siswa siswa;

  const NilaiPage({
    super.key,
    required this.siswa,
  });

  @override
  State<NilaiPage> createState() => _NilaiPageState();
}

class _NilaiPageState extends State<NilaiPage> {
  final NilaiService _nilaiService = NilaiService();

  static const Color _pink = Color(0xFFF0CBEB);
  static const Color _background = Color(0xFFFFF8FD);

  bool _isLoading = true;
  String? _errorMessage;
  List<Mapel> _daftarMapel = [];

  @override
  void initState() {
    super.initState();
    _loadMapel();
  }

  Future<void> _loadMapel() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _nilaiService.getMapelSiswa(widget.siswa.nis);

      if (!mounted) return;

      setState(() {
        _daftarMapel = data;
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
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: _buildNavigasiBawah(),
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
          const Text(
            'Nilai',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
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
            'Daftar Mata Pelajaran',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'Pilih mata pelajaran untuk melihat nilai tugas anak.',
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
      return _buildPesan(
        Icons.error_outline,
        _errorMessage!,
        tombol: true,
      );
    }

    if (_daftarMapel.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadMapel,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 80),
            Icon(Icons.menu_book_outlined, size: 48, color: Colors.black38),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Belum ada mata pelajaran pada jadwal kelas siswa.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMapel,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        itemCount: _daftarMapel.length,
        itemBuilder: (context, index) {
          final mapel = _daftarMapel[index];

          return Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 7),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: _pink.withValues(alpha: 0.8)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 5,
              ),
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFF2DFFF),
                child: Icon(Icons.menu_book, color: Colors.black87),
              ),
              title: Text(
                mapel.namaMapel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text(
                'Ketuk untuk melihat nilai tugas',
                style: TextStyle(fontSize: 10),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NilaiDetailPage(
                      siswa: widget.siswa,
                      mapel: mapel,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildPesan(
    IconData icon,
    String pesan, {
    bool tombol = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: Colors.redAccent),
            const SizedBox(height: 10),
            Text(pesan, textAlign: TextAlign.center),
            if (tombol) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _loadMapel,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ],
        ),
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
