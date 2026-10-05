import 'package:flutter/material.dart';
import 'screens/splash/splash_page.dart';

void main() {
  runApp(const SiPantauApp());
}

class SiPantauApp extends StatelessWidget {
  const SiPantauApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SiPantau',
      home: const SplashPage(),
    );
  }
}