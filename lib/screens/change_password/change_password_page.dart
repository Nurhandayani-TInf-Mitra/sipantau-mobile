import 'package:flutter/material.dart';

import '../../services/user_service.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() =>
      _ChangePasswordPageState();
}

class _ChangePasswordPageState
    extends State<ChangePasswordPage> {
  final UserService userService = UserService();

  final TextEditingController passwordLamaController =
      TextEditingController();

  final TextEditingController passwordBaruController =
      TextEditingController();

  final TextEditingController konfirmasiPasswordController =
      TextEditingController();

  bool _obscurePasswordLama = true;
  bool _obscurePasswordBaru = true;
  bool _obscureKonfirmasiPassword = true;

  bool _isLoading = false;

  @override
  void dispose() {
    passwordLamaController.dispose();
    passwordBaruController.dispose();
    konfirmasiPasswordController.dispose();

    super.dispose();
  }

  // ==========================================================
  // MENAMPILKAN PESAN
  // ==========================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================================
  // POP-UP KEBERHASILAN
  // ==========================================================

  Future<void> _showSuccessDialog() async {
    if (!mounted) return;

    debugPrint(
      '[GANTI PASSWORD] Memulai dialog keberhasilan.',
    );

    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Ganti Password',
            textAlign: TextAlign.center,
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 56,
              ),
              SizedBox(height: 12),
              Text(
                'SUKSES',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () {
                debugPrint(
                  '[GANTI PASSWORD] Tombol OK ditekan.',
                );

                Navigator.of(
                  dialogContext,
                  rootNavigator: true,
                ).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF0CBEB),
                foregroundColor: Colors.black,
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

    debugPrint(
      '[GANTI PASSWORD] Dialog ditutup.',
    );
  }

  // ==========================================================
  // GANTI PASSWORD
  // ==========================================================

  Future<void> _gantiPassword() async {
    if (_isLoading) return;

    final passwordLama =
        passwordLamaController.text.trim();

    final passwordBaru =
        passwordBaruController.text.trim();

    final konfirmasiPassword =
        konfirmasiPasswordController.text.trim();

    // Validasi input.
    if (passwordLama.isEmpty ||
        passwordBaru.isEmpty ||
        konfirmasiPassword.isEmpty) {
      _showMessage('Semua password harus diisi.');
      return;
    }

    if (passwordBaru != konfirmasiPassword) {
      _showMessage(
        'Konfirmasi password baru tidak sesuai.',
      );
      return;
    }

    if (passwordLama == passwordBaru) {
      _showMessage(
        'Password baru harus berbeda dengan password lama.',
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    debugPrint(
      '[GANTI PASSWORD] Mengirim permintaan ke API.',
    );

    // Mengubah password melalui API.
    try {
      await userService.changePassword(
        passwordLama: passwordLama,
        passwordBaru: passwordBaru,
      );
    } catch (e, stackTrace) {
      debugPrint(
        '[GANTI PASSWORD] API gagal: $e',
      );
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        e.toString().replaceFirst('Exception: ', ''),
      );

      return;
    }

    if (!mounted) return;

    debugPrint(
      '[GANTI PASSWORD] API berhasil.',
    );

    setState(() {
      _isLoading = false;
    });

    // Kosongkan formulir setelah berhasil.
    passwordLamaController.clear();
    passwordBaruController.clear();
    konfirmasiPasswordController.clear();

    // Simpan navigator halaman sebelum membuka dialog.
    final pageNavigator = Navigator.of(context);

    // Tampilkan pop-up keberhasilan.
    await _showSuccessDialog();

    if (!mounted) return;

    // Kembali ke halaman Profil setelah dialog ditutup.
    if (pageNavigator.canPop()) {
      pageNavigator.pop();
    }
  }

  // ==========================================================
  // FIELD PASSWORD
  // ==========================================================

  Widget _buildPasswordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      enabled: !_isLoading,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: const Icon(
          Icons.lock_outline,
        ),
        suffixIcon: IconButton(
          onPressed: onToggleVisibility,
          icon: Icon(
            obscureText
                ? Icons.visibility_off
                : Icons.visibility,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF0CBEB),
        title: const Text('Ganti Password'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ganti Password',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Masukkan password lama dan password baru '
              'untuk mengganti password akun Anda.',
              style: TextStyle(fontSize: 14),
            ),

            const SizedBox(height: 28),

            // Password lama.
            _buildPasswordField(
              label: 'Password Lama',
              hint: 'Masukkan password lama',
              controller: passwordLamaController,
              obscureText: _obscurePasswordLama,
              onToggleVisibility: () {
                setState(() {
                  _obscurePasswordLama =
                      !_obscurePasswordLama;
                });
              },
            ),

            const SizedBox(height: 16),

            // Password baru.
            _buildPasswordField(
              label: 'Password Baru',
              hint: 'Masukkan password baru',
              controller: passwordBaruController,
              obscureText: _obscurePasswordBaru,
              onToggleVisibility: () {
                setState(() {
                  _obscurePasswordBaru =
                      !_obscurePasswordBaru;
                });
              },
            ),

            const SizedBox(height: 16),

            // Konfirmasi password baru.
            _buildPasswordField(
              label: 'Konfirmasi Password Baru',
              hint: 'Masukkan kembali password baru',
              controller: konfirmasiPasswordController,
              obscureText: _obscureKonfirmasiPassword,
              onToggleVisibility: () {
                setState(() {
                  _obscureKonfirmasiPassword =
                      !_obscureKonfirmasiPassword;
                });
              },
            ),

            const SizedBox(height: 28),

            // Tombol ganti password.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    _isLoading ? null : _gantiPassword,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Icon(Icons.lock_reset),
                label: Text(
                  _isLoading
                      ? 'Menyimpan...'
                      : 'Ganti Password',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF0CBEB),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Password baru harus berbeda dari password lama.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}