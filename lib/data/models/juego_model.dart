class JuegoModel {
  final int? id;
  final String nombre;
  final String? descripcion;

  JuegoModel({this.id, required this.nombre, this.descripcion});

  factory JuegoModel.fromJson(Map<String, dynamic> json) => JuegoModel(
    id: json['id'],
    nombre: json['nombre'] ?? json['name'] ?? '',
    descripcion: json['descripcion'],
  );
}
