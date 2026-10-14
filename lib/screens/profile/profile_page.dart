import 'package:flutter/material.dart';

import '../../models/orang_tua.dart';
import '../../models/siswa.dart';

class ProfilePage extends StatelessWidget {
  final OrangTua? orangTua;
  final List<Siswa> daftarSiswa;
  final String username;

  const ProfilePage({
    super.key,
    required this.orangTua,
    required this.daftarSiswa,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        18,
        16,
        18,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ==========================================
          // FOTO PROFIL + USERNAME
          // ==========================================

          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 42,
                  child: Icon(
                    Icons.person,
                    size: 48,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  username,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ==========================================
          // DATA ORANG TUA
          // ==========================================

          const Text(
            'Data Orang Tua',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Divider(),

          _buildInfoRow(
            'Nama Lengkap',
            orangTua?.namaOrtu ?? '-',
          ),

          _buildInfoRow(
            'ID Orang Tua',
            '${orangTua?.idOrtu ?? '-'}',
          ),

          _buildInfoRow(
            'Alamat',
            orangTua?.alamat ?? '-',
          ),

          _buildInfoRow(
            'No. HP',
            orangTua?.noHp ?? '-',
          ),

          const SizedBox(height: 24),

          // ==========================================
          // DATA ANAK
          // ==========================================

          const Text(
            'Data Anak',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Divider(),

          if (daftarSiswa.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(
                vertical: 10,
              ),
              child: Text(
                'Belum ada data anak yang terhubung.',
              ),
            ),

          ...daftarSiswa.map(
            (siswa) => Padding(
              padding: const EdgeInsets.only(
                bottom: 12,
              ),
              child: _buildChildCard(siswa),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================
  // ROW INFORMASI ORANG TUA
  // ==============================================

  Widget _buildInfoRow(
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          Expanded(
            child: Text(
              ': $value',
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================
  // CARD DATA ANAK
  // ==============================================

  Widget _buildChildCard(
    Siswa siswa,
  ) {
    return Card(
      color: const Color(0xFFF8F8F8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            Text(
              siswa.namaSiswa,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'NIS : ${siswa.nis}',
            ),

            Text(
              'NISN : ${siswa.nisn}',
            ),

            Text(
              'Kelas : ${siswa.namaKelas}',
            ),

          ],
        ),
      ),
    );
  }
}