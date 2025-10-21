import 'package:flutter/material.dart';
import '../data/models/publicacion_model.dart';
import '../data/services/publicaciones_service.dart';
import '../data/services/api_client.dart';

class PublicacionesProvider with ChangeNotifier {
  PublicacionesService? _service;
  List<PublicacionModel> _publicaciones = [];
  bool _isLoading = false;
  String? _error;

  List<PublicacionModel> get publicaciones => _publicaciones;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> _ensureServiceInitialized() async {
    if (_service == null) {
      final client = await ApiClient.create();
      _service = PublicacionesService(client);
    }
  }

  Future<void> fetchPublicaciones() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _ensureServiceInitialized();
      final data = await _service!.all();
      _publicaciones = data;
    } catch (e) {
      _error = 'Error al cargar publicaciones: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addPublicacion(Map<String, dynamic> payload) async {
    try {
      await _ensureServiceInitialized();
      final nueva = await _service!.create(payload);
      _publicaciones.insert(0, nueva);
      notifyListeners();
    } catch (e) {
      _error = 'Error al crear publicación: $e';
    }
  }

  Future<void> updatePublicacion(int id, Map<String, dynamic> payload) async {
    try {
      await _ensureServiceInitialized();
      await _service!.update(id, payload);
      final index = _publicaciones.indexWhere((p) => p.id == id);
      if (index != -1) {
        _publicaciones[index] =
            _publicaciones[index].copyWithFromMap(payload);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error al actualizar publicación: $e';
    }
  }

  Future<void> deletePublicacion(int id) async {
    try {
      await _ensureServiceInitialized();
      await _service!.delete(id);
      _publicaciones.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Error al eliminar publicación: $e';
    }
  }
}
