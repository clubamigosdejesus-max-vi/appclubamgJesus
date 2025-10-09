import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  final String baseUrl;
  final int timeoutMs;

  ApiClient._internal(this.baseUrl, this.timeoutMs);

  static Future<ApiClient> create() async {
    await dotenv.load();
    final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:3000';
    final timeout = int.tryParse(dotenv.env['API_TIMEOUT'] ?? '10000') ?? 10000;
    return ApiClient._internal(baseUrl, timeout);
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<http.Response> get(String path) async {
    final token = await _getToken();
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String,String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return http.get(uri, headers: headers).timeout(Duration(milliseconds: timeoutMs));
  }

  Future<http.Response> post(String path, Map<String, dynamic> body) async {
    final token = await _getToken();
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String,String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return http.post(uri, headers: headers, body: jsonEncode(body)).timeout(Duration(milliseconds: timeoutMs));
  }

  Future<http.Response> put(String path, Map<String, dynamic> body) async {
    final token = await _getToken();
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String,String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return http.put(uri, headers: headers, body: jsonEncode(body)).timeout(Duration(milliseconds: timeoutMs));
  }

  Future<http.Response> delete(String path) async {
    final token = await _getToken();
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String,String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    return http.delete(uri, headers: headers).timeout(Duration(milliseconds: timeoutMs));
  }
}
