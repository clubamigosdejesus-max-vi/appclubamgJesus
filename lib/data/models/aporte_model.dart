class AporteModel {
  final int? id;
  final int usuarioId;
  final double monto;
  final String metodoPago;
  final String estado;

  AporteModel({
    this.id,
    required this.usuarioId,
    required this.monto,
    required this.metodoPago,
    required this.estado,
  });

  factory AporteModel.fromJson(Map<String, dynamic> json) => AporteModel(
    id: json['id'],
    usuarioId: json['usuario_id'],
    monto: (json['monto'] as num).toDouble(),
    metodoPago: json['metodo_pago'],
    estado: json['estado'],
  );

  Map<String, dynamic> toJson() => {
    'usuario_id': usuarioId,
    'monto': monto,
    'metodo_pago': metodoPago,
    'estado': estado,
  };
}
