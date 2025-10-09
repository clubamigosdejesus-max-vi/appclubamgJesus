import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/custom_input.dart';
import '../../core/widgets/custom_button.dart';
import '../../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final docCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Iniciar Sesión')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CustomInput(hint: 'Número de documento', controller: docCtrl),
            SizedBox(height:10),
            CustomInput(hint: 'Contraseña', controller: passCtrl, obscure:true),
            SizedBox(height:20),
            auth.loading ? CircularProgressIndicator() :
            CustomButton(label: 'Iniciar sesión', onPressed: () async {
              try {
                await auth.login(docCtrl.text.trim(), passCtrl.text);
                // navegar home
                Navigator.pushReplacementNamed(context, '/home');
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            }),
            TextButton(onPressed: () => Navigator.pushNamed(context, '/register'), child: Text('Crear cuenta')),
          ],
        ),
      ),
    );
  }
}
