import 'package:flutter/material.dart';
import '../../core/widgets/custom_input.dart';
import '../../core/widgets/custom_button.dart';
import 'package:provider/provider.dart';
import '../../data/services/api_client.dart';
import '../../data/services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  @override State<RegisterPage> createState() => _RegisterPageState();
}
class _RegisterPageState extends State<RegisterPage> {
  final nombre = TextEditingController();
  final doc = TextEditingController();
  final pass = TextEditingController();

  bool loading = false;

  Future<void> submit() async {
    setState((){loading=true;});
    final client = await ApiClient.create();
    final authService = AuthService(client);
    try {
      await authService.register({
        'nombreCompleto': nombre.text,
        'numeroDocumento': doc.text,
        'passwordHash': pass.text,
        // añade resto campos si quieres
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Usuario creado')));
      Navigator.pop(context);
    } catch(e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState((){loading=false;});
    }
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Registro')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CustomInput(hint: 'Nombre completo', controller: nombre),
            CustomInput(hint: 'Documento', controller: doc),
            CustomInput(hint: 'Contraseña', controller: pass, obscure: true),
            SizedBox(height:20),
            loading ? CircularProgressIndicator() : CustomButton(label: 'Registrar', onPressed: submit)
          ],
        ),
      ),
    );
  }
}
