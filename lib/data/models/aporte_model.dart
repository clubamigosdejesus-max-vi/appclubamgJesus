class AporteModel {
  final int? id;
  final int usuarioId;
  final double monto;
  final String metodoPago;
  final String estado;
  final String? descripcion;
  final String? fecha;

  // Getters para compatibilidad
  double get valor => monto;

  AporteModel({
    this.id,
    required this.usuarioId,
    required this.monto,
    required this.metodoPago,
    required this.estado,
    this.descripcion,
    this.fecha,
  });

  factory AporteModel.fromJson(Map<String, dynamic> json) => AporteModel(
        id: json['id'],
        usuarioId: json['usuario_id'] ?? json['usuarioId'] ?? 0,
        monto: (json['monto'] as num?)?.toDouble() ?? 0.0,
        metodoPago: json['metodo_pago'] ?? json['metodoPago'] ?? '',
        estado: json['estado'] ?? 'pendiente',
        descripcion: json['descripcion'],
        fecha: json['fecha'],
      );

  Map<String, dynamic> toJson() => {
        'usuario_id': usuarioId,
        'monto': monto,
        'metodo_pago': metodoPago,
        'estado': estado,
        if (descripcion != null) 'descripcion': descripcion,
        if (fecha != null) 'fecha': fecha,
      };
}
