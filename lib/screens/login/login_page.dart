import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/session_service.dart';
import '../dashboard/dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool ingatSaya = false;
  bool _obscurePassword = true;

  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final AuthService authService = AuthService();
  final SessionService sessionService = SessionService();

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    // Memeriksa input kosong
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Username dan password wajib diisi.',
          ),
        ),
      );

      return;
    }

    try {
      final result = await authService.login(
        username,
        password,
      );

      if (!mounted) return;

      if (result != null) {
        await sessionService.simpanSession(
          token: result.token,
          username: result.username,
          role: result.role,
          ingatSaya: ingatSaya,
        );

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DashboardPage(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Username atau password salah.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Terjadi kesalahan: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBEAF8),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),

          child: Column(
            children: [

              // Logo
              Image.asset(
                'assets/images/sipantau-logo.png',
                height: 250,
                ),
              
              const SizedBox(height: 1),

              // Nama Aplikasi
              const Text(
                'SiPantau',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 4),

              // Deskripsi
              const Text(
                'Sistem Pemantauan Akademik dan Perilaku Siswa',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Color.fromARGB(221, 30, 0, 120),
                ),
              ),

              const SizedBox(height: 15),

              // Box Login
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),

                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: Colors.grey.shade700,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Judul Form
                    const Center(
                      child: Text(
                        'Masuk ke sistem',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Label Username
                    const Text(
                      'Username',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 7),

                    // Input Username
                    TextField(
                      controller: usernameController,
                      
                      decoration: InputDecoration(
                        hintText: 'Masukkan username',
                        filled: true,
                        fillColor: const Color(0xFFF5DFF2),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: Icon(Icons.person),

                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Label Password
                    const Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 7),

                    // Input Password
                    TextField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Masukkan password',
                        // Icon gembok
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          ),
                          // Icon mata
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        filled: true,
                        fillColor: const Color(0xFFF5DFF2),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Ingat Saya + Lupa Password
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        // Ingat Saya
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                            value: ingatSaya,
                            activeColor: const Color(0xFF8E44AD),
                            
                            onChanged: (value) {
                              setState(() {
                                ingatSaya = value ?? false;
                              });
                            },
                            ),

                            const Text(
                              'Ingat Saya',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            )
                          ],
                        ),

                        // Lupa Password
                        TextButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text(
                                    'Lupa Password?',
                                  ),

                                  content: const Text(
                                    'Silahkan hubungi admin sekolah'
                                    ' untuk melakukan reset password.',
                                  ),

                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      
                                      child: const Text(
                                        'OK',
                                      ),
                                    ),
                                  ],
                                );
                              }
                            );
                          },

                          child: const Text(
                            'Lupa Password?',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF8E44AD),
                            ),
                          ),
                        )
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Tombol Login
                    Center(
                      child: SizedBox(
                        width: 120,
                        height: 45,

                        child: ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF5DFF2),
                            foregroundColor: Colors.black,

                            elevation: 0,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        )
      ),
    );
  }
}