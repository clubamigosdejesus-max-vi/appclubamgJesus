import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/aportes_provider.dart';
import '../../core/widgets/custom_input.dart';
import '../../core/widgets/custom_button.dart';

class AportesPage extends StatefulWidget {
  @override State<AportesPage> createState() => _AportesPageState();
}

class _AportesPageState extends State<AportesPage> {
  final montoCtrl = TextEditingController();
  final metodo = TextEditingController(text: 'MercadoPago');

  @override Widget build(BuildContext context) {
    final aportes = Provider.of<AportesProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Aportes')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(children: [
          CustomInput(hint: 'Monto', controller: montoCtrl),
          SizedBox(height:10),
          CustomButton(label: 'Donar', onPressed: () async {
            final payload = {
              'monto': double.tryParse(montoCtrl.text) ?? 0.0,
              'metodo_pago': metodo.text,
            };
            try {
              final r = await aportes.create(payload);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Aporte registrado #${r.id}')));
            } catch(e) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
            }
          }),
          Expanded(child: ListView.builder(
            itemCount: aportes.items.length,
            itemBuilder: (_, i) => ListTile(
              title: Text('Aporte \$${aportes.items[i].monto}'),
              subtitle: Text(aportes.items[i].estado),
            ),
          ))
        ]),
      ),
    );
  }
}
