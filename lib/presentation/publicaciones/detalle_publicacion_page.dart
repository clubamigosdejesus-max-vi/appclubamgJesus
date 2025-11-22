import 'package:flutter/material.dart';
import 'package:clubamgj/data/models/publicacion_model.dart';
import 'package:clubamgj/presentation/admin/admin_editar_post_page.dart';
import 'package:clubamgj/core/widgets/safe_network_image.dart';

class DetallePublicacionPage extends StatelessWidget {
  final PublicacionModel publicacion;

  const DetallePublicacionPage({super.key, required this.publicacion});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle publicación'),
        backgroundColor: Colors.blueAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // volver al panel administrativo (si venimos desde admin)
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final updated = await Navigator.push<bool?>(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminEditarPostPage(publicacion: publicacion),
                ),
              );
              if (updated == true) {
                // si se editó, volver atrás para que la lista se refresque (opcional)
                Navigator.pop(context, true);
              }
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (publicacion.imagenUrl.isNotEmpty)
              SafeNetworkImage(
                publicacion.imagenUrl,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    publicacion.titulo,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (publicacion.fecha != null)
                    Text(
                      publicacion.fecha!,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    publicacion.descripcion,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Volver al panel administrativo'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
