import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:clubamgj/data/models/estadistica_model.dart';
import 'package:clubamgj/data/services/estadisticas_service.dart';
import 'widgets/admin_navbar.dart';

class AdminGraficosPage extends StatefulWidget {
  const AdminGraficosPage({super.key});

  @override
  State<AdminGraficosPage> createState() => _AdminGraficosPageState();
}

class _AdminGraficosPageState extends State<AdminGraficosPage> {
  final EstadisticasService _service = EstadisticasService();
  String _mesSeleccionado = 'Enero';
  bool _cargando = false;
  List<Estadistica> _datosMes = [];
  List<Estadistica> _resumenAnual = [];

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final datosMes = await _service.getEstadisticasPorMes(_mesSeleccionado);
    final resumenAnual = await _service.getResumenAnual();
    setState(() {
      _datosMes = datosMes;
      _resumenAnual = resumenAnual;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F7FB),
      bottomNavigationBar: const AdminNavbar(currentIndex: 2),
      body: SafeArea(
        child: _cargando
            ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Image.asset('lib/assets/logos/logo_club.png', height: 80),
                    const SizedBox(height: 10),
                    const Text(
                      'PANEL GRÁFICO',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Filtro por mes
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButton<String>(
                        value: _mesSeleccionado,
                        isExpanded: true,
                        underline: const SizedBox(),
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
                        items: const [
                          'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
                          'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
                        ].map((mes) {
                          return DropdownMenuItem(value: mes, child: Text(mes));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _mesSeleccionado = val);
                            _cargarDatos();
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 📈 Gráfico mensual
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Text(
                              'Movimientos del mes de $_mesSeleccionado',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 250,
                              child: SfCartesianChart(
                                primaryXAxis: CategoryAxis(title: AxisTitle(text: 'Semana')),
                                primaryYAxis: NumericAxis(title: AxisTitle(text: 'Movimientos')),
                                tooltipBehavior: TooltipBehavior(enable: true),
                                series: <CartesianSeries<dynamic, dynamic>>[
                                  LineSeries<Estadistica, String>(
                                    dataSource: _datosMes,
                                    xValueMapper: (e, _) => 'Semana ${e.semana}',
                                    yValueMapper: (e, _) => e.movimientos,
                                    markerSettings: const MarkerSettings(isVisible: true),
                                    color: Colors.blueAccent,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 📊 Gráfico anual
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            const Text(
                              'Resumen de movimientos del año',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 250,
                              child: SfCartesianChart(
                                primaryXAxis: CategoryAxis(title: AxisTitle(text: 'Mes')),
                                primaryYAxis: NumericAxis(title: AxisTitle(text: 'Movimientos')),
                                tooltipBehavior: TooltipBehavior(enable: true),
                                series: <CartesianSeries<dynamic, dynamic>>[
                                  ColumnSeries<Estadistica, String>(
                                    dataSource: _resumenAnual,
                                    xValueMapper: (e, _) => e.mes,
                                    yValueMapper: (e, _) => e.movimientos,
                                    color: Colors.teal,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
