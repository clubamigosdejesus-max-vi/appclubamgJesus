import 'package:flutter/material.dart';
import '../data/models/aporte_model.dart';
import '../data/services/aportes_service.dart';

class AportesProvider with ChangeNotifier {
  final AportesService service;
  List<AporteModel> items = [];

  AportesProvider(this.service);

  Future<void> fetchAll() async {
    items = await service.all();
    notifyListeners();
  }

  Future<AporteModel> create(Map<String,dynamic> payload) async {
    final r = await service.create(payload);
    items.add(r);
    notifyListeners();
    return r;
  }
}
