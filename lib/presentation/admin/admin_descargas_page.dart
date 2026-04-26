import 'package:flutter/material.dart';
import 'package:clubamgj/data/services/estadisticas_service.dart';
import 'package:clubamgj/data/models/estadistica_model.dart';
import 'widgets/admin_navbar.dart';

class AdminDescargasPage extends StatefulWidget {
  const AdminDescargasPage({super.key});

  @override
  State<AdminDescargasPage> createState() => _AdminDescargasPageState();
}

class _AdminDescargasPageState extends State<AdminDescargasPage> {
  final EstadisticasService _service = EstadisticasService();
  bool _cargando = false;

  List<Estadistica> _movimientosSemanales = [];
  List<Estadistica> _movimientosMensuales = [];

  @override
  void initState() {
    super.initState();
    _cargarDatos(); 
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final enero = await _service.getEstadisticasPorMes("Enero");
    final anual = await _service.getResumenAnual();
    setState(() {
      _movimientosSemanales = enero;
      _movimientosMensuales = anual;
      _cargando = false;
    });
  }

  void _descargarExcel(String nombre) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("📥 Descargando $nombre.xlsx..."),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.blueAccent,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F7FB),
  bottomNavigationBar: const AdminNavbar(currentIndex: 0),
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
                      'PANEL DE DESCARGAS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 📆 Movimientos semanales
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            const Text(
                              'MOVIMIENTOS SEMANALES',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const Divider(),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _movimientosSemanales.length,
                              itemBuilder: (context, index) {
                                final item = _movimientosSemanales[index];
                                return ListTile(
                                  leading: const Icon(Icons.insert_chart, color: Colors.green),
                                  title: Text('Semana ${item.semana} / ${item.mes}'),
                                  subtitle: Text('${item.movimientos} movimientos'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.download, color: Colors.blueAccent),
                                    onPressed: () => _descargarExcel(
                                      'Semana_${item.semana}_${item.mes}',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 📅 Movimientos mensuales
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            const Text(
                              'MOVIMIENTOS MENSUALES',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                            const Divider(),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _movimientosMensuales.length,
                              itemBuilder: (context, index) {
                                final item = _movimientosMensuales[index];
                                return ListTile(
                                  leading: const Icon(Icons.calendar_month, color: Colors.teal),
                                  title: Text('Mes ${item.mes}'),
                                  subtitle: Text('${item.movimientos} movimientos'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.download, color: Colors.blueAccent),
                                    onPressed: () => _descargarExcel('Mes_${item.mes}'),
                                  ),
                                );
                              },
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
