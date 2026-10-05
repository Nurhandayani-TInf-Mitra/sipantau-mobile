import 'package:flutter/material.dart';

import '../dashboard/dashboard_page.dart';
import '../login/login_page.dart';
import '../../services/session_service.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {

  final SessionService sessionService =
      SessionService();
  
  @override
  void initState() {
    super.initState();
    cekLogin();
  }

  Future<void> cekLogin() async {

    final token = await sessionService.getToken();
    final ingatSaya = await sessionService.getIngatSaya();

    if (!mounted) return;

    if (token != null && ingatSaya) {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DashboardPage(),
        ),
      );

    } else {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}