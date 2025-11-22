import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/aportes_provider.dart';
import 'aporte_confirmacion_page.dart';
import 'package:url_launcher/url_launcher.dart';

class AportePagoPage extends StatefulWidget {
  final double monto;
  const AportePagoPage({super.key, required this.monto});

  @override
  State<AportePagoPage> createState() => _AportePagoPageState();
}

class _AportePagoPageState extends State<AportePagoPage> {
  String metodo = 'Mercado Pago';

  @override
  Widget build(BuildContext context) {
    final aportes = Provider.of<AportesProvider>(context, listen: false);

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
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset('lib/assets/logos/logo_club.png', height: 80),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Monto que deseas aportar:'),
                    const SizedBox(height: 8),
                    Text('\$${widget.monto.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 20),
                    const Text('Medio de pago:'),
                    RadioListTile<String>(
                      title: const Text('Mercado Pago'),
                      value: 'MercadoPago',
                      groupValue: metodo,
                      onChanged: (v) => setState(() => metodo = v!),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          final payload = {
                            'usuarioId': 1,
                            'monto': widget.monto,
                            'descripcion': 'Aporte desde app',
                          };
                          try {
                            // create preference via provider
                            final result = await aportes.createPreference(payload);
                            final initPoint = result['init_point'] ?? result['initPoint'] ?? result['savedAporte']?['init_point'];
                            final preferenceId = result['preferenceId'] ?? result['id'];

                            if (initPoint != null) {
                              // launch in external browser
                              final uri = Uri.parse(initPoint as String);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              } else {
                                throw 'No se pudo abrir el navegador';
                              }
                              // navigate to confirmation screen (pass saved aporte id if available)
                              final aporteId = (result['savedAporte'] != null) ? (result['savedAporte']['id'] ?? 0) : 0;
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AporteConfirmacionPage(aporteId: aporteId, monto: widget.monto),
                                ),
                              );
                            } else {
                              throw 'No se obtuvo init_point de Mercado Pago';
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF009FB7),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 14),
                        ),
                        child: const Text('Confirmar'),
                      ),
                    ),
                  ],
                ),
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
