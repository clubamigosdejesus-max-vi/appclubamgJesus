import 'package:flutter/material.dart';
import 'aporte_pago_page.dart';

class AporteInicioPage extends StatefulWidget {
  const AporteInicioPage({super.key});

  @override
  State<AporteInicioPage> createState() => _AporteInicioPageState();
}

class _AporteInicioPageState extends State<AporteInicioPage> {
  final montoCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA8E3E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA8E3E8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('lib/assets/logos/logo_club.png', height: 80),
              const SizedBox(height: 20),
              const Text(
                'En este espacio podrás apoyar al Club Amigos de Jesús de manera voluntaria',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 30),
              const Text('¿Cuánto deseas aportar?',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(
                controller: montoCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  final monto = double.tryParse(montoCtrl.text);
                  if (monto != null && monto > 0) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AportePagoPage(monto: monto),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF009FB7),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                ),
                child: const Text('Siguiente'),
              ),
              const SizedBox(height: 40),
              Image.asset(
                'lib/assets/logos/logo_deeco.png',
                height: 100,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
