import 'dart:convert';
import '../models/juego_model.dart';
import 'api_client.dart';

class JuegosService {
  final ApiClient client;
  JuegosService(this.client);

  Future<List<JuegoModel>> all() async {
    final r = await client.get('/juegos');
    if (r.statusCode == 200) {
      final list = jsonDecode(r.body) as List;
      return list.map((e) => JuegoModel.fromJson(e)).toList();
    }
    throw Exception('Error juegos');
  }
}
