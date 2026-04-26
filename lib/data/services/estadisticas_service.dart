import 'package:clubamgj/data/models/estadistica_model.dart';

class EstadisticasService {
  // Simulación: obtén datos de un mes
  Future<List<Estadistica>> getEstadisticasPorMes(String mes) async {
    await Future.delayed(const Duration(milliseconds: 500)); // Simular carga
    final semanas = [1, 2, 3, 4];
    return semanas.map((s) {
      return Estadistica(
        mes: mes,
        semana: s,
        movimientos: (10 + (s * 5)), // valor simulado
      );
    }).toList();
  }

  // Para todos los meses del año
  Future<List<Estadistica>> getResumenAnual() async {
    await Future.delayed(const Duration(milliseconds: 600));
    final meses = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return meses.map((m) {
      return Estadistica(mes: m, semana: 0, movimientos: (20 + meses.indexOf(m) * 8));
    }).toList();
  }
}
