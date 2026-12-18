import 'package:flutter/material.dart';

import '../models/ai_analisis.dart';
import '../models/siswa.dart';
import '../services/ai_analisis_service.dart';

class AiAnalisisCard extends StatefulWidget {
  final Siswa siswa;

  const AiAnalisisCard({
    super.key,
    required this.siswa,
  });

  @override
  State<AiAnalisisCard> createState() => _AiAnalisisCardState();
}

class _AiAnalisisCardState extends State<AiAnalisisCard> {
  final AiAnalisisService _service = AiAnalisisService();

  late Future<AiAnalisis> _futureAnalisis;

  @override
  void initState() {
    super.initState();
    _futureAnalisis = _service.getAnalisisSiswa(widget.siswa.nis);
  }

  @override
  void didUpdateWidget(covariant AiAnalisisCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.siswa.nis != widget.siswa.nis) {
      _futureAnalisis = _service.getAnalisisSiswa(widget.siswa.nis);
    }
  }

  void _muatUlang() {
    setState(() {
      _futureAnalisis = _service.getAnalisisSiswa(widget.siswa.nis);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AiAnalisis>(
      future: _futureAnalisis,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildContainer(
            child: const Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Sedang memuat analisis akademik dan perilaku...',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Color(0xFFB7791F),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Analisis AI belum dapat ditampilkan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString().replaceFirst(
                    'Exception: ',
                    '',
                  ),
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _muatUlang,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Coba Lagi'),
                  ),
                ),
              ],
            ),
          );
        }

        final analisis = snapshot.data;

        if (analisis == null) {
          return const SizedBox.shrink();
        }

        return _buildAnalisis(analisis);
      },
    );
  }

  Widget _buildAnalisis(AiAnalisis analisis) {
    final Color warna = _warnaKategori(
      analisis.kategoriPengawasan,
    );

    return _buildContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul analisis
          const Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: Color(0xFF8E44AD),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Analisis Pendampingan Siswa',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Kategori hasil AI
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: warna.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Keputusan utama AI
                Text(
                  analisis.labelPendampingan,
                  style: TextStyle(
                    color: warna,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                // Hasil linguistik Fuzzy Mamdani
                Text(
                  'Hasil analisis: ${analisis.kategoriPengawasan}',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Variabel input analisis
          _buildNilaiRow(
            'Akademik',
            analisis.nilaiAkademik,
          ),

          const SizedBox(height: 8),

          _buildNilaiRow(
            'Kehadiran',
            analisis.nilaiKehadiran,
          ),

          const SizedBox(height: 8),

          _buildNilaiRow(
            'Perilaku',
            analisis.menggunakanPerilaku
                ? analisis.nilaiPerilaku
                : null,
          ),

          const SizedBox(height: 12),

          const Divider(height: 1),

          const SizedBox(height: 10),

          // Periode analisis
          Text(
            'Periode analisis: '
            '${_formatTanggal(analisis.tanggalMulai)} '
            's.d. ${_formatTanggal(analisis.tanggalAkhir)}',
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black87,
            ),
          ),

          // Keterangan penggunaan nilai akademik
          if (analisis.menggunakanNilaiTerakhir) ...[
            const SizedBox(height: 7),

            _buildKeterangan(
              Icons.info_outline,
              analisis.keteranganAkademik ??
                  'Akademik menggunakan nilai terakhir yang tersedia.',
            ),
          ],

          // Keterangan data perilaku
          if (!analisis.menggunakanPerilaku) ...[
            const SizedBox(height: 7),

            _buildKeterangan(
              Icons.info_outline,
              analisis.keteranganPerilaku ??
                  'Analisis tidak mencakup data Perilaku.',
            ),
          ],
        ],
      ),
    );
  }

  // Baris nilai variabel
  Widget _buildNilaiRow(String label, double? nilai) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13),
          ),
        ),
        Text(
          nilai == null
              ? 'Tidak tersedia'
              : nilai.toStringAsFixed(2),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Keterangan tambahan
  Widget _buildKeterangan(
    IconData icon,
    String pesan,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 15,
          color: Colors.black54,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            pesan,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  // Container utama
  Widget _buildContainer({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF0CBEB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  // Warna berdasarkan output Fuzzy Mamdani
  Color _warnaKategori(String kategori) {
    switch (kategori) {
      case 'Cukup':
        return const Color(0xFF2E8B57);

      case 'Sedang':
        return const Color(0xFFB7791F);

      case 'Lebih Ketat':
        return const Color(0xFFD9485F);

      default:
        return const Color(0xFF6B7280);
    }
  }

  // Format tanggal
  String _formatTanggal(String tanggal) {
    if (tanggal.isEmpty) return '-';

    final bagian = tanggal.split('-');

    if (bagian.length != 3) return tanggal;

    return '${bagian[2]}/${bagian[1]}/${bagian[0]}';
  }
}
