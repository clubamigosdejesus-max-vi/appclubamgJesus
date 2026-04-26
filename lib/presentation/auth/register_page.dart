import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  // Controladores de texto
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _tipoDocController = TextEditingController();
  final TextEditingController _numeroDocController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _fechaController = TextEditingController();
  final TextEditingController _celularController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _barrioController = TextEditingController();
  final TextEditingController _parroquiaController = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _nombreController.dispose();
    _tipoDocController.dispose();
    _numeroDocController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fechaController.dispose();
    _celularController.dispose();
    _direccionController.dispose();
    _barrioController.dispose();
    _parroquiaController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_nombreController.text.isEmpty ||
        _tipoDocController.text.isEmpty ||
        _numeroDocController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showSnackBar("Por favor completa todos los campos.", Colors.orange);
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackBar("Las contraseñas no coinciden.", Colors.red);
      return;
    }

    setState(() => _currentPage++);
    _pageController.nextPage(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _previousPage() {
    if (_currentPage > 0) {
      setState(() => _currentPage--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _register() async {
    if (_fechaController.text.isEmpty ||
        _celularController.text.isEmpty ||
        _direccionController.text.isEmpty ||
        _barrioController.text.isEmpty ||
        _parroquiaController.text.isEmpty) {
      _showSnackBar("Por favor completa todos los campos.", Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    // 🔹 Simulación temporal de registro
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      _showSnackBar("Cuenta creada con éxito 🎉", Colors.green);
      Future.delayed(const Duration(milliseconds: 800), () {
        context.go('/');
      });
    }

    setState(() => _isLoading = false);
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: Colors.white),
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool obscure = false, VoidCallback? onToggle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
          suffixIcon: onToggle != null
              ? IconButton(
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.blueAccent,
                  ),
                  onPressed: onToggle,
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F7FB),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _currentPage == 0
                      ? () => context.pop()
                      : _previousPage,
                ),
              ],
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // -------- Página 1 --------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'lib/assets/logos/logo_club.png',
                          height: 100,
                        ),
                        const SizedBox(height: 30),
                        _buildTextField("Nombre Completo", _nombreController),
                        _buildTextField("Tipo de Documento", _tipoDocController),
                        _buildTextField("Número de Documento", _numeroDocController),
                        _buildTextField(
                          "Contraseña",
                          _passwordController,
                          obscure: _obscurePassword,
                          onToggle: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        _buildTextField(
                          "Confirmar Contraseña",
                          _confirmPasswordController,
                          obscure: _obscureConfirmPassword,
                          onToggle: () {
                            setState(() {
                              _obscureConfirmPassword = !_obscureConfirmPassword;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 60),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "SIGUIENTE",
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // -------- Página 2 --------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'lib/assets/logos/logo_club.png',
                          height: 100,
                        ),
                        const SizedBox(height: 30),
                        _buildTextField("Fecha de Nacimiento", _fechaController),
                        _buildTextField("Número de Celular", _celularController),
                        _buildTextField("Dirección", _direccionController),
                        _buildTextField("Barrio", _barrioController),
                        _buildTextField("Parroquia", _parroquiaController),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 60),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  "CREAR CUENTA",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 16),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Image.asset(
              'lib/assets/logos/logo_deeco.png',
              height: 100,
              width: 100,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
