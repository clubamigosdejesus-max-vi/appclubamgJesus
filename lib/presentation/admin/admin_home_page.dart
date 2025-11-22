import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/services/api_client.dart';
import '../../data/services/aportes_service.dart';
import '../../data/models/aporte_model.dart';
import 'widgets/admin_navbar.dart';
import '../../data/services/banner_service.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:async';
import 'package:clubamgj/core/widgets/safe_network_image.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

 class _AdminHomePageState extends State<AdminHomePage> {
  bool _cargandoMov = false;
  List<AporteModel> _movimientos = [];
  Map<String, double> _datosSemana = {}; // día de la semana -> total aportes

  VoidCallback? _bannerListener;
  final TextEditingController _bannerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarMovimientos();
    // inicializar banner
    _bannerListener = () {
      if (mounted) setState(() {});
    };
    BannerService.instance.init().then((_) {
      setState(() {});
      _bannerController.text = BannerService.instance.bannerUrlNotifier.value ?? '';
      BannerService.instance.bannerUrlNotifier.addListener(_bannerListener!);
    });
  }

  Future<void> _cargarMovimientos() async {
    setState(() => _cargandoMov = true);
    try {
      final client = await ApiClient.create();
      final service = AportesService(client);
      final lista = await service.all();
      
      // ordena por fecha descendente si viene, sino deja como está
      lista.sort((a, b) {
        final fa = DateTime.tryParse(a.fecha ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
        final fb = DateTime.tryParse(b.fecha ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
        return fb.compareTo(fa);
      });
      
      // Calcular datos de la semana (últimos 7 días)
      _datosSemana = _calcularDatosSemana(lista);
      
      setState(() => _movimientos = lista.take(10).toList());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cargando movimientos: $e')),
      );
    } finally {
      if (mounted) setState(() => _cargandoMov = false);
    }
  }

  Map<String, double> _calcularDatosSemana(List<AporteModel> aportes) {
    final ahora = DateTime.now();
    final haceUnaSemana = ahora.subtract(const Duration(days: 7));
    final dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    
    // Inicializa todos los días en 0
    final resultado = <String, double>{};
    for (int i = 6; i >= 0; i--) {
      final dia = ahora.subtract(Duration(days: i));
      final nombreDia = dias[(dia.weekday - 1) % 7];
      final key = '${nombreDia} ${dia.day}';
      resultado[key] = 0.0;
    }
    
    // Suma aportes por día
    for (final aporte in aportes) {
      final fechaStr = aporte.fecha;
      if (fechaStr == null || fechaStr.isEmpty) continue;
      
      final fecha = DateTime.tryParse(fechaStr);
      if (fecha == null) continue;
      if (fecha.isBefore(haceUnaSemana)) continue;
      
      final nombreDia = dias[(fecha.weekday - 1) % 7];
      final key = '${nombreDia} ${fecha.day}';
      
      if (resultado.containsKey(key)) {
        resultado[key] = (resultado[key] ?? 0) + aporte.monto;
      }
    }
    
    return resultado;
  }

  String _formatFecha(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  String _formatMoneda(double v) {
    // Formato simple en COP sin paquete intl para evitar dependencias extra aquí
    return '4${v.toStringAsFixed(0)}';
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3F7FB),
      bottomNavigationBar: const AdminNavbar(currentIndex: 1),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Logo superior
                Image.asset('lib/assets/logos/logo_club.png', height: 80),
                const SizedBox(height: 10),

                const Text(
                  'PANEL ADMINISTRATIVO',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),

                // Botones principales
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () => context.go('/admin/posts'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: const Text('PUBLICACIONES'),
                    ),
                    ElevatedButton(
                      onPressed: () => context.go('/admin/posts'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: const Text('EDITAR POSTS'),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Banner editor
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Banner homepage', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _bannerController,
                          decoration: const InputDecoration(
                            labelText: 'URL de la imagen',
                            hintText: 'https://ejemplo.com/banner.jpg',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: () async {
                                final url = _bannerController.text.trim();
                                await BannerService.instance.setBannerUrl(url.isEmpty ? null : url);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Banner actualizado')));
                              },
                              child: const Text('Guardar'),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () async {
                                _bannerController.clear();
                                await BannerService.instance.setBannerUrl(null);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Banner eliminado')));
                              },
                              child: const Text('Eliminar'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.file_upload),
                              label: const Text('Seleccionar y subir'),
                              onPressed: () async {
                                // pick image
                                final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
                                if (result == null || result.files.isEmpty) return;
                                final file = result.files.first;
                                final bytes = file.bytes;
                                final name = file.name;
                                if (bytes == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo leer el archivo')));
                                  return;
                                }

                                // Validate size (max 5 MB)
                                const maxBytes = 5 * 1024 * 1024;
                                if (file.size > maxBytes) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El archivo excede el límite de 5 MB')));
                                  return;
                                }

                                // Validate minimal dimensions (recommended)
                                try {
                                  final u8 = Uint8List.fromList(bytes);
                                  final completer = Completer<ui.Image>();
                                  ui.decodeImageFromList(u8, (img) => completer.complete(img));
                                  final img = await completer.future;
                                  if (img.width < 400 || img.height < 200) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('La imagen es muy pequeña. Se recomiendan al menos 400×200 px')));
                                    return;
                                  }
                                } catch (_) {
                                  // ignore decode errors and proceed; server-side will validate too
                                }

                                try {
                                  final client = await ApiClient.create();
                                  final streamed = await client.upload('/banner/upload', bytes, name);
                                  final resp = await http.Response.fromStream(streamed);
                                  if (resp.statusCode == 200 || resp.statusCode == 201) {
                                    final body = jsonDecode(resp.body);
                                    final url = body['url'] as String?;
                                    if (url != null) {
                                      await BannerService.instance.setBannerUrl(url);
                                      _bannerController.text = url;
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Imagen subida y banner actualizado')));
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Respuesta inválida del servidor')));
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error subiendo imagen: ${resp.statusCode}')));
                                  }
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (BannerService.instance.bannerUrlNotifier.value != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SafeNetworkImage(
                              BannerService.instance.bannerUrlNotifier.value!,
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Tarjeta de gráfico de la semana (simulada)
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Movimientos de la semana (7 días)',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blueAccent),
                        ),
                        const SizedBox(height: 10),
                        _cargandoMov
                            ? Container(
                                height: 150,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.grey.shade100,
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.blueAccent,
                                  ),
                                ),
                              )
                            : _datosSemana.isEmpty
                                ? Container(
                                    height: 150,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.grey.shade100,
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'Sin datos de la semana',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ),
                                  )
                                : Container(
                                    height: 150,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.grey.shade50,
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: _datosSemana.entries.map((entry) {
                                        final maxValor = _datosSemana.values.reduce((a, b) => a > b ? a : b);
                                        final alturaRelativa = maxValor > 0 ? (entry.value / maxValor) : 0.0;
                                        
                                        return Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 2),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                if (entry.value > 0)
                                                  Text(
                                                    '\$${entry.value.toStringAsFixed(0)}',
                                                    style: const TextStyle(fontSize: 9, color: Colors.black54),
                                                  ),
                                                const SizedBox(height: 2),
                                                Container(
                                                  width: double.infinity,
                                                  height: 100 * alturaRelativa + 10,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        Colors.blueAccent.shade400,
                                                        Colors.blueAccent.shade200,
                                                      ],
                                                      begin: Alignment.bottomCenter,
                                                      end: Alignment.topCenter,
                                                    ),
                                                    borderRadius: const BorderRadius.vertical(
                                                      top: Radius.circular(4),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  entry.key.split(' ')[0], // solo día de semana
                                                  style: const TextStyle(fontSize: 10, color: Colors.black87),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Segunda tarjeta - listado de movimientos (como descargas)
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Movimientos recientes',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blueAccent,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Actualizar',
                              onPressed: _cargarMovimientos,
                              icon: const Icon(Icons.refresh, color: Colors.blueAccent),
                            )
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (_cargandoMov)
                          const Center(child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(color: Colors.blueAccent),
                          ))
                        else if (_movimientos.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('Sin movimientos registrados', style: TextStyle(color: Colors.black54)),
                          )
                        else
                          ListView.separated(
                            itemCount: _movimientos.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            separatorBuilder: (_, __) => const Divider(height: 8),
                            itemBuilder: (context, index) {
                              final m = _movimientos[index];
                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFB2DFDB),
                                  child: Icon(Icons.person, color: Colors.teal),
                                ),
                                title: Text('Usuario #${m.usuarioId}'),
                                subtitle: Text(_formatFecha(m.fecha)),
                                trailing: Text(
                                  _formatMoneda(m.monto),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  @override
  void dispose() {
    if (_bannerListener != null) {
      BannerService.instance.bannerUrlNotifier.removeListener(_bannerListener!);
    }
    _bannerController.dispose();
    super.dispose();
  }
}
