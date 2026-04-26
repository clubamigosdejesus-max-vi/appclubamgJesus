import 'usuario_model.dart';

class AuthResponse {
  final String token;
  final UsuarioModel usuario;

  AuthResponse({required this.token, required this.usuario});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'],
      usuario: UsuarioModel.fromJson(json['usuario']),
    );
  }
}
