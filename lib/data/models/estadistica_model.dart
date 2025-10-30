class Estadistica {
  final String mes;
  final int semana;
  final int movimientos;

  Estadistica({
    required this.mes,
    required this.semana,
    required this.movimientos,
  });

  factory Estadistica.fromJson(Map<String, dynamic> json) => Estadistica(
        mes: json['mes'],
        semana: json['semana'],
        movimientos: json['movimientos'],
      );

  Map<String, dynamic> toJson() => {
        'mes': mes,
        'semana': semana,
        'movimientos': movimientos,
      };
}
