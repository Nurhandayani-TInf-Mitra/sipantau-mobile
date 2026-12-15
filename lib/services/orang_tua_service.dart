import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/orang_tua.dart';
import 'session_service.dart';

class OrangTuaService {
  static const String baseUrl =
      'http://192.168.100.2:9090/api';

  final SessionService sessionService =
      SessionService();

  Future<OrangTua?> getOrangTua() async {
    final token =
        await sessionService.getToken();

    if (token == null) {
      return null;
    }

    final response = await http.get(
      Uri.parse('$baseUrl/ortu'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data =
          jsonDecode(response.body);

      if (data.isNotEmpty) {
        return OrangTua.fromJson(data[0]);
      }
    }

    return null;
  }
}