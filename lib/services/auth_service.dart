import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/login_response.dart';

class AuthService {

  static const String baseUrl =
      'http://192.168.100.2:9090/api/auth';

  Future<LoginResponse?> login(
    String username,
    String password,
  ) async {

    final response = await http.post(
      Uri.parse('$baseUrl/login'),

      headers: {
        'Content-Type': 'application/json',
      },

      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      return LoginResponse.fromJson(data);
    }

    return null;
  }
}