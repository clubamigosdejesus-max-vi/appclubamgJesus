import 'package:flutter/material.dart';
import 'package:clubamgj/data/services/publicaciones_service.dart';
import 'package:clubamgj/data/models/publicacion_model.dart';
import 'package:clubamgj/data/services/api_client.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/publicaciones/detalle_publicacion_page.dart';
import 'package:clubamgj/core/widgets/safe_network_image.dart';

class AdminPublicacionesPage extends StatefulWidget {
  const AdminPublicacionesPage({super.key});

  @override
  State<AdminPublicacionesPage> createState() => _AdminPublicacionesPageState();
}

class _AdminPublicacionesPageState extends State<AdminPublicacionesPage> {
  late PublicacionesService servicio;
  Future<List<PublicacionModel>>? futurasPublicaciones;

  @override
  void initState() {
    super.initState();
    // Inicializa el servicio con ApiClient y carga publicaciones
    ApiClient.create().then((client) {
      servicio = PublicacionesService(client);
      setState(() {
        futurasPublicaciones = servicio.all();
      });
    });
  }

  void _eliminar(int id) async {
    await servicio.delete(id);
    setState(() {
      futurasPublicaciones = servicio.all();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("🗑️ Publicación eliminada")),
    );
  }

  void _nuevaPublicacion() async {
    final payload = {
      'titulo': 'Nueva publicación',
      'descripcion': 'Contenido de ejemplo generado automáticamente.',
      // enviamos imagenPath para que coincida con la entidad del backend
      'imagenPath': 'https://picsum.photos/400?random=${DateTime.now().second}',
      'fecha': DateTime.now().toIso8601String(),
    };
    await servicio.create(payload);
    setState(() {
      futurasPublicaciones = servicio.all();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAFF),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Pop safely: si no hay nada que poppear, ir al home del admin
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              context.go('/admin');
            }
          },
        ),
        title: const Text("📢 Publicaciones"),
        backgroundColor: Colors.blueAccent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nuevaPublicacion,
        label: const Text("Nueva"),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.blueAccent,
      ),
      body: futurasPublicaciones == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<PublicacionModel>>(
        future: futurasPublicaciones,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final publicaciones = snapshot.data!;
          if (publicaciones.isEmpty) {
            return const Center(child: Text("No hay publicaciones aún."));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.8,
            ),
            itemCount: publicaciones.length,
            itemBuilder: (_, i) {
              final p = publicaciones[i];
              return GestureDetector(
                onTap: () async {
                  final updated = await Navigator.push<bool?>(
                    context,
                    MaterialPageRoute(builder: (_) => DetallePublicacionPage(publicacion: p)),
                  );
                  if (updated == true) {
                    setState(() {
                      futurasPublicaciones = servicio.all();
                    });
                  }
                },
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SafeNetworkImage(
                          p.imagenUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.titulo,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 15)),
                            const SizedBox(height: 4),
                            if (p.fecha != null)
                              Text(
                                _formatFecha(p.fecha!),
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                            const SizedBox(height: 6),
                            Text(
                              p.descripcion,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _eliminar(p.id),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatFecha(String iso) {
    try {
      final dt = DateTime.tryParse(iso);
      if (dt == null) return iso;
      return DateFormat('dd/MM/yyyy').format(dt);
    } catch (_) {
      return iso;
    }
  }
}
