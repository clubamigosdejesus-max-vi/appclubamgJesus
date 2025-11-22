import 'dart:convert';
import '../models/aporte_model.dart';
import 'api_client.dart';

class AportesService {
  final ApiClient client;
  AportesService(this.client);

  Future<List<AporteModel>> all() async {
    final r = await client.get('/aportes');
    if (r.statusCode == 200) {
      final list = jsonDecode(r.body) as List;
      return list.map((e) => AporteModel.fromJson(e)).toList();
    }
    throw Exception('Error al obtener aportes');
  }

  Future<AporteModel> create(Map<String,dynamic> payload) async {
    final r = await client.post('/aportes', payload);
    if (r.statusCode == 201 || r.statusCode == 200) {
      return AporteModel.fromJson(jsonDecode(r.body));
    }
    throw Exception('Error creando aporte');
  }

  // Aquí integrarás Mercado Pago: backend debe dar preference id o link

  Future<Map<String, dynamic>> createPreference(Map<String, dynamic> data) async {
    // backend endpoint: /aportes/create-preference
    final r = await client.post('/aportes/create-preference', data);
    if (r.statusCode == 200 || r.statusCode == 201) {
      return jsonDecode(r.body) as Map<String, dynamic>;
    }
    // include server response to aid debugging
    String body = r.body;
    throw Exception('Error creando preferencia de pago (status: ${r.statusCode}): $body');
  }

  Future<AporteModel> getById(int id) async {
    final r = await client.get('/aportes/$id');
    if (r.statusCode == 200) {
      return AporteModel.fromJson(jsonDecode(r.body));
    }
    throw Exception('Error al obtener aporte por id');
  }
}
