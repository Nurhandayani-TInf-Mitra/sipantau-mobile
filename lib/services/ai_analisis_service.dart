import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ai_analisis.dart';
import 'session_service.dart';

class AiAnalisisService {
  static const String baseUrl =
      'http://192.168.100.2:9090/api';

  final SessionService sessionService = SessionService();

  Future<AiAnalisis> getAnalisisSiswa(String nis) async {
    final token = await sessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Sesi login tidak ditemukan. Silakan login kembali.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/ai/analisis/$nis'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Format respons analisis AI tidak valid.');
      }
      return AiAnalisis.fromJson(decoded);
    }

    if (response.statusCode == 401) {
      throw Exception('Sesi login telah berakhir. Silakan login kembali.');
    }

    if (response.statusCode == 403) {
      throw Exception('Anda tidak memiliki akses untuk melihat analisis siswa ini.');
    }

    throw Exception(
      'Gagal memuat analisis AI (HTTP ${response.statusCode}).',
    );
  }
}
