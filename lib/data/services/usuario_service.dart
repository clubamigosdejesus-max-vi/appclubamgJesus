import 'dart:convert';
import '../models/usuario_model.dart';
import 'api_client.dart';

class UsuarioService {
  final ApiClient client;
  UsuarioService(this.client);

  Future<UsuarioModel> getById(int id) async {
    final r = await client.get('/usuarios/$id');
    if (r.statusCode == 200) {
      return UsuarioModel.fromJson(jsonDecode(r.body));
    }
    throw Exception('Error al obtener usuario');
  }

  Future<List<UsuarioModel>> getAll() async {
    final r = await client.get('/usuarios');
    if (r.statusCode == 200) {
      final list = jsonDecode(r.body) as List;
      return list.map((e) => UsuarioModel.fromJson(e)).toList();
    }
    throw Exception('Error al obtener usuarios');
  }
}
