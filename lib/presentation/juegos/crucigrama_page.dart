import 'dart:math';
import 'package:flutter/material.dart';

class CrucigramaPage extends StatefulWidget {
  const CrucigramaPage({super.key});

  @override
  State<CrucigramaPage> createState() => _CrucigramaPageState();
}

class _CrucigramaPageState extends State<CrucigramaPage> {
  final int filas = 10;
  final int columnas = 10;

  late List<List<String>> respuestaGrid;
  late List<List<String>> userGrid;
  late List<Map<String, String>> seleccionDiaria;

  /// ✅ BASE GRANDE DE PALABRAS (SELECCIONA 6 NUEVAS AUTOMÁTICAMENTE CADA DÍA)
  final List<Map<String, String>> bancoPalabras = [
    {"palabra": "FE", "pista": "Virtud cristiana fundamental."},
    {"palabra": "DIOS", "pista": "Creador del universo."},
    {"palabra": "CRUZ", "pista": "Símbolo del sacrificio de Jesús."},
    {"palabra": "AMOR", "pista": "Lo que Dios nos enseña como mandamiento."},
    {"palabra": "PAZ", "pista": "Jesús nos la dejó en el corazón."},
    {"palabra": "ORAR", "pista": "Hablar con Dios."},
    {"palabra": "JESUS", "pista": "Hijo de Dios."},
    {"palabra": "LUZ", "pista": "Jesús dijo ser esto del mundo."},
    {"palabra": "ALMA", "pista": "Nuestra esencia eterna."},
    {"palabra": "BIBLIA", "pista": "Libro sagrado cristiano."},
    {"palabra": "GRACIA", "pista": "Don gratuito de Dios."},
    {"palabra": "SANTO", "pista": "Lo que pertenece a Dios."},
    {"palabra": "CIELO", "pista": "Meta final del cristiano."},
    {"palabra": "ANGEL", "pista": "Mensajero de Dios."},
    {"palabra": "PADRE", "pista": "Primera persona de la Trinidad."},
    {"palabra": "HIJO", "pista": "Segunda persona de la Trinidad."},
    {"palabra": "ESPIRITU", "pista": "Dador de vida espiritual."},
    {"palabra": "IGLESIA", "pista": "Comunidad de creyentes."},
    {"palabra": "FE", "pista": "Creer sin ver."},
    {"palabra": "GLORIA", "pista": "Lo que damos a Dios con el alma."},
    {"palabra": "RESURRECCION", "pista": "Jesús la vivió al tercer día."},
    {"palabra": "ESPERANZA", "pista": "Confianza en las promesas de Dios."},
    {"palabra": "CARIDAD", "pista": "Amor en acción hacia el prójimo."},
    {"palabra": "SERVIR", "pista": "Acto cristiano hacia los demás."},
    {"palabra": "ALABANZA", "pista": "Canto para honrar a Dios."},
    {"palabra": "SALMO", "pista": "Poemas sagrados en la Biblia."},
    {"palabra": "REY", "pista": "Jesús es llamado así eternamente."},
    {"palabra": "PASTOR", "pista": "Jesús cuida su rebaño como."},
    {"palabra": "FE", "pista": "Guía al cristiano en la vida."},
    {"palabra": "VIDA", "pista": "Jesús dijo ser “el camino, la verdad y la ___”."},
    // Puedes agregar más sin límite
  ];

  final Map<Point, int> markers = {};

  @override
  void initState() {
    super.initState();
    _generarSeleccionDiaria();
    _generarCrucigrama();
  }

  void _generarSeleccionDiaria() {
    final seed = DateTime.now().year * 1000 +
        DateTime.now().month * 100 +
        DateTime.now().day;
    final random = Random(seed);
    final copia = [...bancoPalabras]..shuffle(random);
    seleccionDiaria = copia.take(6).toList();
  }

  /// ✅ CORRECCIÓN: NO PISA PALABRAS + COLOCA LOS NÚMEROS CORRECTAMENTE
 void _generarCrucigrama() {
  final random = Random(DateTime.now().year * 10000 + DateTime.now().month * 100 + DateTime.now().day);
  respuestaGrid = List.generate(filas, (_) => List.generate(columnas, (_) => ' '));
  userGrid = List.generate(filas, (_) => List.generate(columnas, (_) => ''));
  markers.clear();

  int contador = 1;

  for (final item in seleccionDiaria) {
    final palabra = item["palabra"]!.toUpperCase();
    bool colocado = false;

    // Si es demasiado larga, saltamos
    if (palabra.length > filas && palabra.length > columnas) continue;

    for (int intentos = 0; intentos < 50 && !colocado; intentos++) {
      final horizontal = Random().nextBool();
      
      if (horizontal && palabra.length > columnas) continue;
      if (!horizontal && palabra.length > filas) continue;

      final startX = random.nextInt(horizontal ? columnas - palabra.length + 1 : columnas);
      final startY = random.nextInt(horizontal ? filas : filas - palabra.length + 1);

      bool puedeColocar = true;

      for (int i = 0; i < palabra.length; i++) {
        final x = horizontal ? startX + i : startX;
        final y = horizontal ? startY : startY + i;

        if (respuestaGrid[y][x] != ' ' && respuestaGrid[y][x] != palabra[i]) {
          puedeColocar = false;
          break;
        }
      }

      if (!puedeColocar) continue;

      // Colocar palabra
      markers[Point(startX, startY)] = contador++;

      for (int i = 0; i < palabra.length; i++) {
        final x = horizontal ? startX + i : startX;
        final y = horizontal ? startY : startY + i;
        respuestaGrid[y][x] = palabra[i];
      }

      colocado = true;
    }
  }
}


  bool _verificar() {
    for (int y = 0; y < filas; y++) {
      for (int x = 0; x < columnas; x++) {
        if (respuestaGrid[y][x] != ' ' &&
            userGrid[y][x].toUpperCase() != respuestaGrid[y][x]) {
          return false;
        }
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE4F7FF),
      appBar: AppBar(
        title: const Text("Crucigrama del día ✝️"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),

      body: Column(
        children: [
          const SizedBox(height: 5),

          /// ✅ TABLERO CENTRADO
          Expanded(
            flex: 2,
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 5)
                      ]),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(filas, (y) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(columnas, (x) {
                        final esLetra = respuestaGrid[y][x] != ' ';
                        final numero = markers[Point(x, y)];

                        return Stack(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              margin: const EdgeInsets.all(1),
                              decoration: BoxDecoration(
                                color: esLetra ? Colors.white : Colors.grey.shade300,
                                border: Border.all(color: Colors.black26),
                              ),
                              child: esLetra
                                  ? TextField(
                                maxLength: 1,
                                textAlign: TextAlign.center,
                                onChanged: (v) => userGrid[y][x] = v,
                                decoration: const InputDecoration(
                                  counterText: "",
                                  border: InputBorder.none,
                                ),
                              )
                                  : null,
                            ),
                            if (numero != null)
                              Positioned(
                                top: 1,
                                left: 2,
                                child: Text("$numero",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                          ],
                        );
                      }),
                    )),
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: seleccionDiaria.length,
              itemBuilder: (_, i) => ListTile(
                leading: Text("${i + 1}."),
                title: Text(seleccionDiaria[i]["pista"]!),
              ),
            ),
          ),

          ElevatedButton(
            onPressed: () {
              final ok = _verificar();
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(ok ? "✅ ¡Correcto!" : "❌ Faltan letras"),
                  content: Text(ok
                      ? "¡Excelente! Has completado el crucigrama."
                      : "Revisa nuevamente tus respuestas."),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text("Verificar respuestas"),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
