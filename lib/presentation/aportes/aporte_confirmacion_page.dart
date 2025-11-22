import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/aportes_provider.dart';

class AporteConfirmacionPage extends StatefulWidget {
  final int aporteId;
  final double monto;
  const AporteConfirmacionPage({super.key, required this.aporteId, required this.monto});

  @override
  State<AporteConfirmacionPage> createState() => _AporteConfirmacionPageState();
}

class _AporteConfirmacionPageState extends State<AporteConfirmacionPage> {
  Timer? _timer;
  bool _paid = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    // Start polling every 4 seconds for payment status
    _checkStatus();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _checkStatus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    final provider = Provider.of<AportesProvider>(context, listen: false);
    final aporte = await provider.getById(widget.aporteId);
    if (aporte == null) return;
    setState(() {
      _status = aporte.estado;
      _paid = aporte.estado.toLowerCase() != 'pending';
    });
    if (_paid) {
      // stop polling once paid (or failed)
      _timer?.cancel();
    }
  }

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
                    if (_paid)
                      const Icon(Icons.check_circle, color: Colors.green, size: 60)
                    else
                      const CircularProgressIndicator(),
                    const SizedBox(height: 10),
                    Text(
                      _paid ? 'Pago Realizado Exitosamente' : 'Esperando confirmación de pago',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    Text('Recibo de Pago #${widget.aporteId}'),
                    Text('Valor total: \$${widget.monto.toStringAsFixed(0)}'),
                    const SizedBox(height: 10),
                    if (_status != null) Text('Estado: $_status'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF009FB7),
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                      ),
                      child: Text(_paid ? 'Finalizar' : 'Volver al inicio'),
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
