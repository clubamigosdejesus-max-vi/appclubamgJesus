import 'dart:convert';
import '../models/publicacion_model.dart';
import 'api_client.dart';

class PublicacionesService {
  final ApiClient client;
  PublicacionesService(this.client);

  Future<List<PublicacionModel>> all() async {
    final r = await client.get('/publicaciones');
    if (r.statusCode == 200) {
      final list = jsonDecode(r.body) as List;
      return list.map((e) => PublicacionModel.fromJson(e)).toList();
    }
    throw Exception('Error publicacions');
  }

  Future<PublicacionModel> create(Map<String,dynamic> payload) async {
    final r = await client.post('/publicaciones', payload);
    if (r.statusCode == 201 || r.statusCode == 200) {
      return PublicacionModel.fromJson(jsonDecode(r.body));
    }
    throw Exception('Error creando publicacion');
  }

  Future<void> update(int id, Map<String,dynamic> payload) async {
    final r = await client.put('/publicaciones/$id', payload);
    if (r.statusCode != 200) {
      throw Exception('Error actualizando publicación');
    }
  }

  Future<void> delete(int id) async {
    final r = await client.delete('/publicaciones/$id');
    if (r.statusCode != 200) throw Exception('Error borrando publicación');
  }
}
