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
}
