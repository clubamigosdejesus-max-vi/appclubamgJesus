import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_response.dart';
import 'api_client.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final ApiClient client;

  AuthService(this.client);

  Future<AuthResponse> login(String numeroDocumento, String password) async {
    final resp = await client.post('/auth/login', {
      'numeroDocumento': numeroDocumento,
      'password': password,
    });

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      // guardar token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', data['token']);
      return AuthResponse.fromJson(data);
    } else {
      throw Exception('Login falló: ${resp.body}');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  Future<void> register(Map<String, dynamic> payload) async {
    final resp = await client.post('/auth/register', payload);
    if (resp.statusCode != 201 && resp.statusCode != 200) {
      throw Exception('Registro falló: ${resp.body}');
    }
  }
}
