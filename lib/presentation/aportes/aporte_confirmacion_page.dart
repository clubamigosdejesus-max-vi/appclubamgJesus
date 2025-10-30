import 'package:flutter/material.dart';

class AporteConfirmacionPage extends StatelessWidget {
  final int aporteId;
  final double monto;
  const AporteConfirmacionPage(
      {super.key, required this.aporteId, required this.monto});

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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('lib/assets/logos/logo_club.png', height: 80),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 60),
                    const SizedBox(height: 10),
                    const Text('Pago Realizado Exitosamente',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    Text('Recibo de Pago #$aporteId'),
                    Text('Valor total: \$${monto.toStringAsFixed(0)}'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.popUntil(
                          context, (route) => route.isFirst),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF009FB7),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 14),
                      ),
                      child: const Text('Confirmar'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
