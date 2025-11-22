import 'package:flutter/material.dart';
import '../data/models/aporte_model.dart';
import '../data/services/aportes_service.dart';

class AportesProvider with ChangeNotifier {
  final AportesService service;
  List<AporteModel> _aportes = [];
  bool _isLoading = false;
  String? _error;

  List<AporteModel> get aportes => _aportes;
  List<AporteModel> get items => _aportes; // Alias para compatibilidad
  bool get isLoading => _isLoading;
  String? get error => _error;

  AportesProvider(this.service);

  Future<void> fetchAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _aportes = await service.all();
    } catch (e) {
      _error = 'Error al cargar aportes: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAportes() async {
    await fetchAll(); // Alias para compatibilidad
  }

  Future<AporteModel> create(Map<String, dynamic> payload) async {
    try {
      final r = await service.create(payload);
      _aportes.add(r);
      notifyListeners();
      return r;
    } catch (e) {
      _error = 'Error al crear aporte: $e';
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createPreference(Map<String, dynamic> payload) async {
    try {
      final r = await service.createPreference(payload);
      // if backend returned a savedAporte, add it to list
      if (r['savedAporte'] != null) {
        try {
          final aporte = AporteModel.fromJson(r['savedAporte']);
          _aportes.add(aporte);
          notifyListeners();
        } catch (_) {}
      }
      return r;
    } catch (e) {
      _error = 'Error al crear preferencia: $e';
      rethrow;
    }
  }

  Future<AporteModel?> getById(int id) async {
    try {
      final r = await service.getById(id);
      // update local cache
      final index = _aportes.indexWhere((a) => a.id == r.id);
      if (index >= 0) {
        _aportes[index] = r;
      } else {
        _aportes.add(r);
      }
      notifyListeners();
      return r;
    } catch (e) {
      _error = 'Error al obtener aporte: $e';
      return null;
    }
  }
}
