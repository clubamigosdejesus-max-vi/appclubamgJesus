import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

class ApiClient {
  final String baseUrl;
  final int timeoutMs;

  ApiClient._internal(this.baseUrl, this.timeoutMs);

  static Future<ApiClient> create() async {
    await dotenv.load();
    String? configured = dotenv.env['API_BASE_URL'];
    String baseUrl;
    if (configured != null && configured.isNotEmpty) {
      baseUrl = configured;
    } else {
      // Choose sensible defaults per platform:
      // - Android emulator (Android Studio AVD) should use 10.0.2.2 to reach host localhost
      // - Web and desktop can use localhost
      if (kIsWeb) {
        baseUrl = 'http://localhost:3000';
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        baseUrl = 'http://10.0.2.2:3000';
      } else {
        baseUrl = 'http://localhost:3000';
      }
    }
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

  /// Upload a file as multipart/form-data under [field] name.
  Future<http.StreamedResponse> upload(String path, List<int> bytes, String filename, {String field = 'file'}) async {
    final token = await _getToken();
    final uri = Uri.parse('$baseUrl$path');
    final request = http.MultipartRequest('POST', uri);
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    // Try to infer image mime type from filename extension so the server (multer)
    // can correctly detect image/* and accept the upload.
    String? subtype;
    final parts = filename.split('.');
    if (parts.length > 1) {
      final ext = parts.last.toLowerCase();
      switch (ext) {
        case 'jpg':
        case 'jpeg':
          subtype = 'jpeg';
          break;
        case 'png':
          subtype = 'png';
          break;
        case 'webp':
          subtype = 'webp';
          break;
        case 'gif':
          subtype = 'gif';
          break;
        case 'bmp':
          subtype = 'bmp';
          break;
        case 'svg':
          subtype = 'svg+xml';
          break;
      }
    }
    if (subtype != null) {
      request.files.add(http.MultipartFile.fromBytes(field, bytes, filename: filename, contentType: MediaType('image', subtype)));
    } else {
      request.files.add(http.MultipartFile.fromBytes(field, bytes, filename: filename));
    }
    final streamed = await request.send().timeout(Duration(milliseconds: timeoutMs));
    return streamed;
  }
}
