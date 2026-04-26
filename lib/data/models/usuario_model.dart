class UsuarioModel {
  final int? id;
  final String nombreCompleto;
  final String numeroDocumento;
  final String rol;
  final String? email;
  // añade más campos si los tienes

  UsuarioModel({
    this.id,
    required this.nombreCompleto,
    required this.numeroDocumento,
    required this.rol,
    this.email,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) => UsuarioModel(
    id: json['id'],
    nombreCompleto: json['nombre_completo'] ?? json['nombreCompleto'] ?? '',
    numeroDocumento: json['numero_documento'] ?? json['numeroDocumento'] ?? '',
    rol: json['rol'] ?? 'usuario',
    email: json['email'],
  );
}
