import 'package:flutter/material.dart';
import '../data/models/publicacion_model.dart';
import '../data/services/publicaciones_service.dart';

class PublicacionesProvider with ChangeNotifier {
  final PublicacionesService service;
  List<PublicacionModel> items = [];
  bool loading = false;

  PublicacionesProvider(this.service);

  Future<void> fetchAll() async {
    loading = true; notifyListeners();
    try {
      items = await service.all();
    } finally {
      loading = false; notifyListeners();
    }
  }

  Future<void> create(Map<String,dynamic> payload) async {
    final p = await service.create(payload);
    items.insert(0, p);
    notifyListeners();
  }
}
