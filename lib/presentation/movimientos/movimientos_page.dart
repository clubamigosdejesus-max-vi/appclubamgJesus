import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/aportes_provider.dart';
import '../../data/models/aporte_model.dart';

class MovimientosPage extends StatefulWidget {
  const MovimientosPage({super.key});

  @override
  State<MovimientosPage> createState() => _MovimientosPageState();
}

class _MovimientosPageState extends State<MovimientosPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<AportesProvider>(context, listen: false).fetchAportes());
  }

  @override
  Widget build(BuildContext context) {
    final aportesProvider = Provider.of<AportesProvider>(context);
    final aportes = aportesProvider.aportes;

    return Scaffold(
      backgroundColor: const Color(0xFFE3F7FB),
      appBar: AppBar(
        title: const Text("Mis Movimientos", style: TextStyle(color: Colors.blueAccent)),
        backgroundColor: const Color(0xFFE3F7FB),
        iconTheme: const IconThemeData(color: Colors.blueAccent),
      ),
      body: aportesProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : aportesProvider.error != null
              ? Center(child: Text(aportesProvider.error!))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: aportes.length,
                  itemBuilder: (context, i) {
                    final AporteModel a = aportes[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: ListTile(
                        leading: const Icon(Icons.monetization_on, color: Colors.blueAccent),
                        title: Text(a.descripcion ?? 'Aporte'),
                        subtitle: Text(a.fecha ?? ''),
                        trailing: Text(
                          "\$${a.valor.toStringAsFixed(2)}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
