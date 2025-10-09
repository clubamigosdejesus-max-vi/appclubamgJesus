import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/publicaciones_provider.dart';

class PublicacionesPage extends StatelessWidget {
  @override Widget build(BuildContext context) {
    final pub = Provider.of<PublicacionesProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Publicaciones')),
      body: Column(children: [
        ElevatedButton(onPressed: ()=> pub.fetchAll(), child: Text('Refrescar')),
        Expanded(
          child: ListView.builder(
            itemCount: pub.items.length,
            itemBuilder: (_,i) => ListTile(
              title: Text(pub.items[i].titulo),
              subtitle: Text(pub.items[i].descripcion),
            ),
          ),
        ),
      ]),
    );
  }
}
