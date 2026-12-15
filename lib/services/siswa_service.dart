import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/siswa.dart';
import 'session_service.dart';

class SiswaService {
  static const String baseUrl =
      'http://192.168.100.2:9090/api';

  final SessionService sessionService =
      SessionService();

  Future<List<Siswa>> getSiswa() async {
    final token =
        await sessionService.getToken();

    if (token == null) {
      return [];
    }

    final response = await http.get(
      Uri.parse('$baseUrl/siswa'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data =
          jsonDecode(response.body);

      return data
          .map(
            (json) => Siswa.fromJson(json),
          )
          .toList();
    }

    return [];
  }
}