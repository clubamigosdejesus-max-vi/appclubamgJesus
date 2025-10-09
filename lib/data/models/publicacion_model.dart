class PublicacionModel {
  final int? id;
  final String titulo;
  final String descripcion;
  final String? imagenPath; // url o path

  PublicacionModel({
    this.id,
    required this.titulo,
    required this.descripcion,
    this.imagenPath,
  });

  factory PublicacionModel.fromJson(Map<String, dynamic> json) => PublicacionModel(
    id: json['id'],
    titulo: json['titulo'] ?? json['title'] ?? '',
    descripcion: json['descripcion'] ?? json['description'] ?? '',
    imagenPath: json['imagen_path'] ?? json['image'] ?? null,
  );
}
