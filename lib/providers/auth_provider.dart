import 'package:flutter/material.dart';
import '../data/models/usuario_model.dart';
import '../data/services/auth_service.dart';
import '../data/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _service;
  UsuarioModel? user;
  String? token;
  bool loading = false;

  AuthProvider(this._service);

  Future<void> initFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('jwt_token');
    // opcional: si quieres decodificar token para user id, etc
    notifyListeners();
  }

  Future<void> login(String numeroDocumento, String password) async {
    loading = true; notifyListeners();
    try {
      final resp = await _service.login(numeroDocumento, password);
      user = resp.usuario;
      token = resp.token;
    } finally {
      loading = false; notifyListeners();
    }
  }

  Future<void> logout() async {
    await _service.logout();
    user = null;
    token = null;
    notifyListeners();
  }
}
