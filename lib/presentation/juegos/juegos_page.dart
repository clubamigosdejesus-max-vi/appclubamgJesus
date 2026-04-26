import 'package:flutter/material.dart';
import 'serpiente_angel_page.dart';
import 'crucigrama_page.dart';

class JuegosPage extends StatelessWidget {
  const JuegosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFE3F7FB),
        appBar: AppBar(
          backgroundColor: const Color(0xFFE3F7FB),
          title: const Text("Juegos", style: TextStyle(color: Colors.blueAccent)),
          bottom: const TabBar(
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(icon: Icon(Icons.gamepad), text: "Ángel"),
              Tab(icon: Icon(Icons.grid_on), text: "Crucigrama"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            SerpienteAngelPage(),
            CrucigramaPage(),
          ],
        ),
      ),
    );
  }
}
