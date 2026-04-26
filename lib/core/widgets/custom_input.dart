import 'package:flutter/material.dart';

class CustomInput extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  const CustomInput({required this.hint, required this.controller, this.obscure=false});

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: obscure,
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
      ),
    );
  }
}
