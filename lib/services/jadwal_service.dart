import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/jadwal.dart';
import 'session_service.dart';

class JadwalService {
  static const String baseUrl = 'http://192.168.100.2:9090/api';

  final SessionService _sessionService = SessionService();

  Future<List<Jadwal>> getJadwal() async {
    final token = await _sessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/jadwal'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! List) {
        throw Exception('Format data jadwal dari server tidak sesuai.');
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map((json) => Jadwal.fromJson(json))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception(
        'Sesi login telah berakhir. Silakan login kembali.',
      );
    }

    if (response.statusCode == 403) {
      throw Exception(
        'Anda tidak memiliki izin untuk melihat data jadwal.',
      );
    }

    throw Exception(
      'Gagal mengambil data jadwal. '
      'Kode respons: ${response.statusCode}.',
    );
  }
}