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
}
