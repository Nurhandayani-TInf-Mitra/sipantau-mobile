import 'dart:convert';

import 'package:http/http.dart' as http;

import 'session_service.dart';

class UserService {
  static const String baseUrl =
      'http://192.168.100.2:9090/api/user';

  final SessionService sessionService =
      SessionService();

  Future<String> changePassword({
    required String passwordLama,
    required String passwordBaru,
  }) async {

    // ==========================================
    // AMBIL TOKEN LOGIN
    // ==========================================

    final token =
        await sessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login tidak ditemukan.',
      );
    }

    // ==========================================
    // REQUEST KE BACKEND
    // ==========================================

    final response = await http.put(
      Uri.parse('$baseUrl/change-password'),

      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },

      body: jsonEncode({
        'passwordLama': passwordLama,
        'passwordBaru': passwordBaru,
      }),
    );

    // ==========================================
    // BERHASIL
    // ==========================================

    if (response.statusCode == 200) {
      return response.body.trim();
    }

    // ==========================================
    // GAGAL
    // ==========================================

    try {
      final data =
          jsonDecode(response.body);

      throw Exception(
        data['message'] ??
            'Gagal mengubah password.',
      );
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }

      throw Exception(
        'Gagal mengubah password. '
        'Kode: ${response.statusCode}',
      );
    }
  }
}