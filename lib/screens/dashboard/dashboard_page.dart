import 'package:flutter/material.dart';
import 'package:sipantau_mobile/screens/absensi/absensi_page.dart';
import 'package:sipantau_mobile/services/perilaku_service.dart';

import '../../models/orang_tua.dart';
import '../../models/siswa.dart';
import '../../services/orang_tua_service.dart';
import '../../services/siswa_service.dart';
import '../../services/nilai_service.dart';
import '../../services/session_service.dart';
import '../profile/profile_page.dart';
import '../splash/splash_page.dart';
import '../change_password/change_password_page.dart';
import '../tugas/tugas_page.dart';
import '../nilai/nilai_page.dart';
import '../perilaku/perilaku_page.dart';
import '../../widgets/ai_analisis_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final OrangTuaService orangTuaService = OrangTuaService();
  final SiswaService siswaService = SiswaService();
  final NilaiService nilaiService = NilaiService();
  final PerilakuService perilakuService = PerilakuService();
  final SessionService sessionService = SessionService();

  OrangTua? orangTua;

  List<Siswa> daftarSiswa = [];

  Siswa? siswaTerpilih;

  String? username;

  bool isLoading = true;
  String? errorMessage;

  int _selectedBottomIndex = 0;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  // ============================================================
  // LOAD DATA DASHBOARD
  // ============================================================

  Future<void> loadDashboard() async {
    try {
      final hasilOrangTua =
          await orangTuaService.getOrangTua();

      final hasilSiswa =
          await siswaService.getSiswa();

      final hasilUsername =
          await sessionService.getUsername();

      if (!mounted) return;

      setState(() {
        orangTua = hasilOrangTua;

        daftarSiswa = hasilSiswa;

        username = hasilUsername;

        // Jika hanya memiliki satu anak,
        // anak tersebut langsung dipilih.
        if (hasilSiswa.length == 1) {
          siswaTerpilih = hasilSiswa.first;
        }

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            'Gagal mengambil data dashboard.';
      });
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Column(
          children: [

            // ==================================================
            // HEADER
            // ==================================================

            _buildHeader(),

            // ==================================================
            // TOMBOL GANTI PASSWORD
            //
            // Hanya tampil ketika halaman Profil dipilih.
            // Posisi berada DI LUAR container pink.
            // ==================================================

            if (_selectedBottomIndex == 1)
              _buildProfilePasswordButton(),

            // ==================================================
            // INFORMASI ORANG TUA
            //
            // Hanya tampil pada halaman Beranda.
            // ==================================================

            if (_selectedBottomIndex == 0 &&
                !isLoading &&
                orangTua != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: _buildParentInformation(),
              ),

            if (_selectedBottomIndex == 0 &&
                !isLoading &&
                orangTua != null)
              const SizedBox(height: 14),

            // ==================================================
            // CONTAINER UTAMA
            // ==================================================

            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(
                  12,
                  4,
                  12,
                  8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x40F0CBEB),
                  border: Border.all(
                    color: const Color(0xFFF0CBEB),
                    width: 2.0,
                  ),
                  borderRadius:
                      BorderRadius.circular(22),
                ),
                child: Column(
                  children: [

                    // ==========================================
                    // ISI CONTAINER
                    // ==========================================

                    Expanded(
                      child:
                          _selectedBottomIndex == 0
                              ? _buildHomeContent()
                              : ProfilePage(
                                  orangTua: orangTua,
                                  daftarSiswa:
                                      daftarSiswa,
                                  username:
                                      username ?? '-',
                                ),
                    ),

                    // ==========================================
                    // BOTTOM NAVIGATION
                    // ==========================================

                    _buildBottomNavigation(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // TOMBOL GANTI PASSWORD - HALAMAN PROFIL
  // ============================================================

  Widget _buildProfilePasswordButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18,
        10,
        18,
        0,
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>
                    const ChangePasswordPage(),  
              ),
            );
          },
          icon: const Icon(
            Icons.lock_outline,
            size: 18,
          ),
          label: const Text(
            'Ganti Password',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            elevation: 1,
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 2),
      color: const Color(0xFFF0CBEB),
      child: Row(
        children: [

          Image.asset(
            'assets/images/sipantau-logo.png',
            width: 130,
            height: 130,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: const [

                Text(
                  'SiPantau',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  'Sistem Pemantauan Akademik dan Perilaku Siswa',
                  style: TextStyle(
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BERANDA
  // ============================================================

  Widget _buildHomeContent() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Text(
          errorMessage!,
          style: const TextStyle(
            fontSize: 16,
          ),
        ),
      );
    }

    if (orangTua == null) {
      return const Center(
        child: Text(
          'Data orang tua tidak ditemukan.',
          style: TextStyle(
            fontSize: 16,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        18,
        16,
        18,
        24,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          if (daftarSiswa.isEmpty)
            _buildNoChildContent()
          else if (daftarSiswa.length > 1 &&
              siswaTerpilih == null)
            _buildChooseChildContent()
          else
            _buildSelectedChildContent(),
        ],
      ),
    );
  }

  // ============================================================
  // INFORMASI ORANG TUA DI BERANDA
  // ============================================================

  Widget _buildParentInformation() {
    return Row(
      children: [

        const CircleAvatar(
          radius: 20,
          child: Icon(
            Icons.person,
            size: 22,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              Text(
                orangTua?.namaOrtu ?? '-',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                'ID Orang Tua: '
                '${orangTua?.idOrtu ?? '-'}',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // PILIH ANAK
  // ============================================================

  Widget _buildChooseChildContent() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        const Text(
          'Silahkan pilih anak yang akan Anda pantau.',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        ...daftarSiswa.map(
          (siswa) => Padding(
            padding:
                const EdgeInsets.only(bottom: 12),
            child: _buildStudentCard(
              siswa,
              showArrow: true,
              onTap: () {
                setState(() {
                  siswaTerpilih = siswa;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // DATA ANAK YANG DIPILIH
  // ============================================================

  Widget _buildSelectedChildContent() {
    final siswa = siswaTerpilih!;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [

        // Tombol pilih anak
        if (daftarSiswa.length > 1) ...[

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  siswaTerpilih = null;
                });
              },
              icon: const Icon(
                Icons.swap_horiz,
                size: 20,
              ),
              label: const Text(
                'Pilih Anak',
              ),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                backgroundColor:
                    const Color(0xFF34C759),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),
        ],

        // Data anak
        _buildStudentCard(
          siswa,
          showArrow: false,
        ),

        const SizedBox(height: 16),

        // Analisis AI untuk anak yang sedang dipilih.
        AiAnalisisCard(
          key: ValueKey(siswa.nis),
          siswa: siswa,
        ),

        const SizedBox(height: 24),

        const Text(
          'Menu Pemantauan',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 14),

        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.25,
          shrinkWrap: true,
          physics:
              const NeverScrollableScrollPhysics(),
          children: [

            _buildMenuCard(
              icon: Icons.assignment,
              title: 'Tugas',
              backgroundColor: const Color(0xFFFAC803),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => TugasPage(
                      siswa: siswaTerpilih!,
                    ),
                  ),
                );
              }
            ),

            _buildMenuCard(
              icon: Icons.assessment,
              title: 'Nilai',
              backgroundColor: const Color(0xFFB6FFAE),
              onTap: siswaTerpilih == null
                  ? null
                  : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NilaiPage(
                          siswa: siswaTerpilih!,
                        ),
                      ),
                    );
                  }
            ),

            _buildMenuCard(
              icon: Icons.calendar_month,
              title: 'Absensi',
              backgroundColor: const Color(0xFFFF2D55),
              onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AbsensiPage(
                          siswa: siswaTerpilih!,
                        ),
                      ),
                    );
                  }
            ),

            _buildMenuCard(
              icon: Icons.psychology,
              title: 'Perilaku',
              backgroundColor: const Color(0xFF09B1FF),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PerilakuPage(
                      siswa: siswaTerpilih!,
                    ),
                  ),
                );
              }
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // TIDAK ADA DATA ANAK
  // ============================================================

  Widget _buildNoChildContent() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Center(
        child: Text(
          'Belum ada data anak yang terhubung.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CARD DATA ANAK
  // ============================================================

  Widget _buildStudentCard(
    Siswa siswa, {
    VoidCallback? onTap,
    bool showArrow = false,
  }) {
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(16),
        side: const BorderSide(
          color: Colors.white,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [

              const CircleAvatar(
                radius: 28,
                child: Icon(
                  Icons.person,
                  size: 30,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    Text(
                      siswa.namaSiswa,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Kelas: ${siswa.namaKelas}',
                      style: const TextStyle(
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'NIS: ${siswa.nis}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),

              if (showArrow)
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MENU PEMANTAUAN
  // ============================================================

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required Color backgroundColor,
    VoidCallback? onTap,
  }) {
    return Card(
      color: backgroundColor,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(16),
        side: const BorderSide(
          color: Colors.white,
        ),
      ),
      child: InkWell(
        borderRadius:
            BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [

            Icon(
              icon,
              size: 40,
            ),

            const SizedBox(height: 9),

            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  Widget _buildBottomNavigation() {
    final bool isProfile =
        _selectedBottomIndex == 1;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF0CBEB),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
          bottom: Radius.circular(22),
        ),
      ),
      child: NavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

      // Saat Profil aktif, index tetap 1.
        selectedIndex: _selectedBottomIndex,

        onDestinationSelected: (index) async {
        // ==========================================
        // BERANDA
        // ==========================================

          if (index == 0) {
            setState(() {
              _selectedBottomIndex = 0;
            });
            return;
          }

        // ==========================================
        // PROFIL
        // ==========================================

          if (index == 1) {
            setState(() {
              _selectedBottomIndex = 1;
            });
            return;
          }

        // ==========================================
        // LOGOUT
        // Hanya tersedia pada halaman Profil.
        // ==========================================

          if (isProfile && index == 2) {
            await sessionService.hapusSession();

            if (!mounted) return;

            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const SplashPage(),
                ),
                (route) => false,
            );
          }
        },

        destinations: [
        // ==========================================
        // BERANDA
        // ==========================================

          const NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
            ),
            selectedIcon: Icon(
              Icons.home,
            ),
            label: 'Beranda',
          ),

        // ==========================================
        // PROFIL
        // ==========================================

          const NavigationDestination(
            icon: Icon(
              Icons.person_outline,
            ),
            selectedIcon: Icon(
              Icons.person,
            ),
            label: 'Profil',
          ),

        // ==========================================
        // LOGOUT
        // Hanya ditampilkan pada halaman Profil.
        // ==========================================

          if (isProfile)
            const NavigationDestination(
              icon: Icon(
                Icons.logout,
              ),
              label: 'Logout',
            ),
        ],
      ),
    );
  }
}