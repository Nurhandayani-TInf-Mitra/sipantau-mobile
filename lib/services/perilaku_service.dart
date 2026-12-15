import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/perilaku.dart';
import '../services/session_service.dart';

class PerilakuService {
  static const String baseUrl = 'http://192.168.100.2:9090/api';

  final SessionService _sessionService = SessionService();

  Future<Map<String, String>> _headers() async {
    final token = await _sessionService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<List<Perilaku>> getPerilaku() async {
    final headers = await _headers();

    final response = await http.get(
      Uri.parse('$baseUrl/perilaku'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data
          .map((item) => Perilaku.fromJson(
                item as Map<String, dynamic>,
              ))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception(
        'Sesi login telah berakhir. Silakan login kembali.',
      );
    }

    if (response.statusCode == 403) {
      throw Exception(
        'Anda tidak memiliki izin mengakses data ini.',
      );
    }

    if (response.statusCode == 404) {
      throw Exception('Endpoint data perilaku tidak ditemukan.');
    }

    throw Exception(
      'Gagal mengambil data perilaku. Kode: ${response.statusCode}',
    );
  }
}
