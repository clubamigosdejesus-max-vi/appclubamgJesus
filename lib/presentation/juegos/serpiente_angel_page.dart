import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SerpienteAngelPage extends StatefulWidget {
  const SerpienteAngelPage({super.key});

  @override
  State<SerpienteAngelPage> createState() => _SerpienteAngelPageState();
}

class _SerpienteAngelPageState extends State<SerpienteAngelPage> {
  static const int filas = 15;
  static const int columnas = 15;
  static const Duration velocidad = Duration(milliseconds: 200);

  List<Point<int>> serpiente = [const Point(7, 7)];
  Point<int> direccion = const Point(1, 0);
  Point<int> comida = const Point(5, 5);
  Timer? timer;
  bool enJuego = true;
  int mejorPuntaje = 0;

  int get _puntaje => serpiente.length - 1;

  @override
  void initState() {
    super.initState();
    _loadHighScore();
    _iniciarJuego();
  }

  void _iniciarJuego() {
    serpiente = [const Point(7, 7)];
    direccion = const Point(1, 0);
    comida = _nuevaComida();
    enJuego = true;
    timer?.cancel();
    timer = Timer.periodic(velocidad, (_) => _mover());
  }

  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      mejorPuntaje = prefs.getInt('angel_highscore') ?? 0;
    });
  }

  Future<void> _saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('angel_highscore', mejorPuntaje);
  }

  Point<int> _nuevaComida() {
    final random = Random();
    Point<int> p;
    do {
      p = Point(random.nextInt(columnas), random.nextInt(filas));
    } while (serpiente.contains(p));
    return p;
  }

  void _mover() {
    if (!enJuego) return;
    final nuevaCabeza = serpiente.first + direccion;

    // verificar colisiones
    if (nuevaCabeza.x < 0 ||
        nuevaCabeza.y < 0 ||
        nuevaCabeza.x >= columnas ||
        nuevaCabeza.y >= filas ||
        serpiente.contains(nuevaCabeza)) {
      setState(() => enJuego = false);
      timer?.cancel();
      return;
    }

    setState(() {
      serpiente.insert(0, nuevaCabeza);
      if (nuevaCabeza == comida) {
        // Come una aureola
        comida = _nuevaComida();
        // Actualiza mejor puntaje si corresponde
        if (_puntaje > mejorPuntaje) {
          mejorPuntaje = _puntaje;
          _saveHighScore();
        }
      } else {
        serpiente.removeLast();
      }
    });
  }

  void _cambiarDireccion(Point<int> nuevaDireccion) {
    // Evita ir hacia atrás directamente
    if (nuevaDireccion + direccion == Point(0, 0)) return;
    setState(() => direccion = nuevaDireccion);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE3F7FB),
        title: const Text(
          "Ángel del Cielo 🪽",
          style: TextStyle(color: Colors.blueAccent),
        ),
        iconTheme: const IconThemeData(color: Colors.blueAccent),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                if (details.delta.dy < 0) _cambiarDireccion(const Point(0, -1));
                if (details.delta.dy > 0) _cambiarDireccion(const Point(0, 1));
              },
              onHorizontalDragUpdate: (details) {
                if (details.delta.dx < 0) _cambiarDireccion(const Point(-1, 0));
                if (details.delta.dx > 0) _cambiarDireccion(const Point(1, 0));
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Haz el tablero un 70% del lado menor disponible (más pequeño)
                  final lado = min(constraints.maxWidth, constraints.maxHeight) * 0.7;
                  return Center(
                    child: SizedBox(
                      width: lado,
                      height: lado,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.blueAccent, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filas * columnas,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columnas,
                          ),
                          itemBuilder: (context, index) {
                            final x = index % columnas;
                            final y = index ~/ columnas;
                            final point = Point(x, y);

                            if (serpiente.first == point) {
                              // Cabeza del ángel (alas)
                              return Center(
                                child: Image.asset(
                                  'lib/assets/icons/alas.png',
                                  width: 20,
                                  height: 20,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Text('😇', style: TextStyle(fontSize: 18)),
                                ),
                              );
                            } else if (serpiente.contains(point)) {
                              // Cuerpo del ángel (estela dorada sin imagen)
                              return Container(
                                margin: const EdgeInsets.all(1),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.amber.shade300,
                                      Colors.amber.shade200,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                              );
                            } else if (point == comida) {
                              // Aureola dorada
                              return Center(
                                child: Image.asset(
                                  'lib/assets/images/aureola.png',
                                  width: 16,
                                  height: 16,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.circle, color: Colors.amber, size: 18),
                                ),
                              );
                            }
                            // Celda vacía con mini bordes
                            return Container(
                              margin: const EdgeInsets.all(0.8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF5FF),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: enJuego
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Puntaje: $_puntaje",
                        style: const TextStyle(fontSize: 16, color: Colors.blueAccent),
                      ),
                      Text(
                        "Mejor: $mejorPuntaje",
                        style: const TextStyle(fontSize: 16, color: Colors.teal),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _iniciarJuego,
                        icon: const Icon(Icons.refresh),
                        label: const Text("Reiniciar"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Mejor puntaje: $mejorPuntaje",
                        style: const TextStyle(fontSize: 14, color: Colors.black54),
                      ),
                    ],
                  ),
          )
        ],
      ),
    );
  }
}
