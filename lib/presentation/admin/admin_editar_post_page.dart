import 'package:flutter/material.dart';
import 'package:clubamgj/data/models/publicacion_model.dart';
import 'package:clubamgj/data/services/publicaciones_service.dart';
import 'package:clubamgj/data/services/api_client.dart';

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
        'imagenUrl': imagen,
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
            const SizedBox(height: 20),
            if (_imagenUrlController.text.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  _imagenUrlController.text,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.broken_image, size: 50),
                  ),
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
