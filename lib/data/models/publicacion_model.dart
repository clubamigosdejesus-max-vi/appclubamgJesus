class PublicacionModel {
  final int id;
  final String titulo;
  final String descripcion;
  final String imagenUrl;
  final String? fecha;

  PublicacionModel({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.imagenUrl,
    this.fecha,
  });

  factory PublicacionModel.fromJson(Map<String, dynamic> json) {
    return PublicacionModel(
      id: json['id'],
      titulo: json['titulo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      // Acepta varias formas que el backend pueda devolver la ruta/URL:
      // imagenPath (entity), imagenUrl (legacy) o imagen_path (DB column).
      imagenUrl: json['imagenPath'] ?? json['imagenUrl'] ?? json['imagen_path'] ?? '',
      fecha: json['fecha'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      // Al enviar al backend usamos 'imagenPath' para coincidir con la entidad
      'imagenPath': imagenUrl,
      'fecha': fecha,
    };
  }

  PublicacionModel copyWithFromMap(Map<String, dynamic> map) {
    return PublicacionModel(
      id: id,
      titulo: map['titulo'] ?? titulo,
      descripcion: map['descripcion'] ?? descripcion,
      imagenUrl: map['imagenUrl'] ?? imagenUrl,
      fecha: map['fecha'] ?? fecha,
    );
  }
}
