import 'package:flutter/material.dart';
import 'package:clubamgj/data/models/publicacion_model.dart';
import 'package:go_router/go_router.dart';
import 'package:clubamgj/data/services/publicaciones_service.dart';
import 'package:clubamgj/data/services/api_client.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:async';
import 'package:clubamgj/core/widgets/safe_network_image.dart';

class AdminEditarPostPage extends StatefulWidget {
  final PublicacionModel publicacion;

  const AdminEditarPostPage({super.key, required this.publicacion});

  @override
  State<AdminEditarPostPage> createState() => _AdminEditarPostPageState();
}

class _AdminEditarPostPageState extends State<AdminEditarPostPage> {
  late TextEditingController _tituloController;
  late TextEditingController _descripcionController;
  late TextEditingController _imagenUrlController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.publicacion.titulo);
    _descripcionController =
        TextEditingController(text: widget.publicacion.descripcion);
    _imagenUrlController =
        TextEditingController(text: widget.publicacion.imagenUrl);
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _imagenUrlController.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    final titulo = _tituloController.text.trim();
    final descripcion = _descripcionController.text.trim();
    final imagen = _imagenUrlController.text.trim();

    if (titulo.isEmpty || descripcion.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor completa todos los campos obligatorios."),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final payload = {
        'titulo': titulo,
        'descripcion': descripcion,
        // enviamos imagenPath para coincidir con la entidad del backend
        'imagenPath': imagen,
      };

      final client = await ApiClient.create();
      final service = PublicacionesService(client);
      await service.update(widget.publicacion.id, payload);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Publicación actualizada correctamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Devuelve true para refrescar la lista
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al actualizar: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              // Si la pantalla se abrió directamente (sin history), volver al admin
              // usamos GoRouter si está disponible
              try {
                // evitamos forzar la dependencia si no existe en el árbol
                // import de go_router no obligatorio aquí; usamos context.mounted via GoRouter
                // Si GoRouter no está en el árbol, fallback a pop
                context.go('/admin');
              } catch (_) {
                if (Navigator.canPop(context)) Navigator.pop(context);
              }
            }
          },
        ),
        backgroundColor: Colors.blueAccent,
        title: const Text("Editar publicación"),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Título",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _tituloController,
              decoration: _inputDecoration("Título de la publicación"),
            ),
            const SizedBox(height: 20),
            const Text(
              "Descripción",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _descripcionController,
              minLines: 4,
              maxLines: 8,
              decoration: _inputDecoration("Contenido o descripción"),
            ),
            const SizedBox(height: 20),
            const Text(
              "URL de la imagen",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _imagenUrlController,
              decoration: _inputDecoration("https://..."),
            ),
            const SizedBox(height: 8),
            const Text(
              'Recomendado — banner/imagen: 1200×400 px (desktop), 800×400 px (mobile). Formato: WebP o JPEG. Peso objetivo <200KB.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                    if (result == null || result.files.isEmpty) return;
                    final file = result.files.first;
                    final bytes = file.bytes;
                    final name = file.name;
                    if (bytes == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo leer el archivo')));
                      return;
                    }

                    // Validate size (max 5 MB)
                    const maxBytes = 5 * 1024 * 1024;
                    if (file.size > maxBytes) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El archivo excede el límite de 5 MB')));
                      return;
                    }

                    // Validate minimal dimensions
                    try {
                      final u8 = Uint8List.fromList(bytes);
                      final completer = Completer<ui.Image>();
                      ui.decodeImageFromList(u8, (img) => completer.complete(img));
                      final img = await completer.future;
                      if (img.width < 400 || img.height < 200) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La imagen es muy pequeña. Se recomiendan al menos 400×200 px')));
                        return;
                      }
                    } catch (_) {
                      // ignore decode errors and proceed; server will validate too
                    }

                    try {
                      final client = await ApiClient.create();
                      final streamed = await client.upload('/banner/upload', bytes, name);
                      final resp = await http.Response.fromStream(streamed);
                      if (resp.statusCode == 200 || resp.statusCode == 201) {
                        final body = jsonDecode(resp.body);
                        final url = body['url'] as String?;
                        if (url != null) {
                          _imagenUrlController.text = url;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Imagen subida')));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Respuesta inválida del servidor')));
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error subiendo imagen: ${resp.statusCode}')));
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Seleccionar imagen'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
                ),
                const SizedBox(width: 12),
                Expanded(child: Container()),
              ],
            ),
            const SizedBox(height: 20),
            if (_imagenUrlController.text.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SafeNetworkImage(
                  _imagenUrlController.text,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _guardarCambios,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.save),
              label: const Text("Guardar cambios"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.black26),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
      ),
    );
  }
}
