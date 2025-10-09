import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../publicaciones/publicaciones_page.dart';
import '../aportes/aportes_page.dart';

class HomePage extends StatelessWidget {
  @override Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Club Amigos de Jesús')),
      body: Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Bienvenido, ${auth.user?.nombreCompleto ?? 'invitado'}'),
          ElevatedButton(onPressed: ()=> Navigator.pushNamed(context, '/publicaciones'), child: Text('Publicaciones')),
          ElevatedButton(onPressed: ()=> Navigator.pushNamed(context, '/aportes'), child: Text('Aportes')),
        ],
      )),
    );
  }
}
