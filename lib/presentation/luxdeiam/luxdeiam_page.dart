import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException, MissingPluginException;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LuxdeiamPage extends StatefulWidget {
  const LuxdeiamPage({super.key});

  @override
  State<LuxdeiamPage> createState() => _LuxdeiamPageState();
}

class _LuxdeiamPageState extends State<LuxdeiamPage> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  // Guardar la suscripción para poder cancelar en dispose
  StreamSubscription<bool>? _playingSub;
  late final String _radioUrl =
      dotenv.env['RADIO_STREAM_URL'] ?? 'https://aplicaciones.tustreaming.co/home/5418df5cbbaecee3';

  // (Eliminado soporte WebView/VDO.Ninja: solo reproducción por botón con stream directo)
  // Stream de prueba para validar que el audio funciona si la URL principal no es directa
  static const String _testStreamUrl =
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';

  @override
  void dispose() {
    // cancelar suscripciones para evitar callbacks después de dispose
    _playingSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Inicializar la sesión de audio para mejores resultados en plataformas móviles
    // y de escritorio. No bloqueamos el initState: configuramos en background.
    // Inicializar AudioSession solo en plataformas soportadas (no web) y
    // evitando llamadas que pueden lanzar MissingPluginException en Windows.
    (() async {
      if (kIsWeb) return;
      if (defaultTargetPlatform == TargetPlatform.windows) {
        debugPrint('Saltando AudioSession en Windows (podría no ser soportado)');
        return;
      }
      try {
        final session = await AudioSession.instance;
        await session.configure(const AudioSessionConfiguration.music());
      } catch (e) {
        // Ignorar si no está disponible, pero loguear para depuración.
        debugPrint('AudioSession configure error: $e');
      }
    })();

    // Escuchar cambios en el estado de reproducción para actualizar el botón
    _playingSub = _player.playingStream.listen((playing) {
      if (mounted) setState(() => _isPlaying = playing);
    }, onError: (e, st) {
      debugPrint('playingStream error: $e');
      debugPrint('$st');
    });
  }

  Future<void> _toggleRadio() async {
    // Envolver todo en un try/catch para capturar cualquier excepción no esperada
    try {
      if (_isPlaying) {
        await _player.stop();
        return;
      }

      // Validar que la URL sea válida y tenga esquema HTTP/HTTPS
      final uri = Uri.tryParse(_radioUrl);
      if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La URL de la emisora no es válida (debe comenzar por http/https).')),
        );
        return;
      }

      debugPrint('LuxDei: setting source $_radioUrl');
      await _player.setAudioSource(AudioSource.uri(uri));
      await _player.play();
      return;
    } on MissingPluginException catch (e, st) {
      debugPrint('MissingPluginException reproduciendo $_radioUrl: $e');
      debugPrint('$st');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Plugin nativo no disponible en esta plataforma: $e')),
      );
      return;
    } on PlatformException catch (e, st) {
      debugPrint('PlatformException reproduciendo $_radioUrl: $e');
      debugPrint('$st');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de plataforma al reproducir: ${e.message}')),
      );
      return;
    } catch (e, st) {
      // Mostrar el stacktrace y el error para depuración
      debugPrint('Error reproduciendo $_radioUrl: $e');
      debugPrint('$st');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al reproducir la emisora: $e')),
      );

      // Intento de fallback con stream de prueba
      try {
        await _player.setAudioSource(AudioSource.uri(Uri.parse(_testStreamUrl)));
        await _player.play();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo abrir la URL de la emisora. Reproduciendo audio de prueba.\n'
              'Asegúrate de usar un enlace de stream directo (por ej. .mp3, .aac, .m3u/.m3u8).',
            ),
            duration: Duration(seconds: 5),
          ),
        );
        return;
      } catch (e2, st2) {
        debugPrint('Error reproduciendo stream de prueba: $e2');
        debugPrint('$st2');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al reproducir (fallback): $e2')),
        );
      }
    }
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir: $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD92B3A), // Color principal de fondo
      appBar: AppBar(
        backgroundColor: const Color(0xFFD92B3A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo dentro de contenedor blanco con bordes redondeados y sombra
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Image.asset(
                  'lib/assets/logos/luxdeiam.png',
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 40),

              // Quitamos reproductor embebido y cualquier enlace externo: solo control con el botón Play/Pause
              const SizedBox(height: 20),

              // Botón Play / Pause
              ElevatedButton(
                onPressed: (kIsWeb || defaultTargetPlatform == TargetPlatform.windows)
                    ? () => _launchURL(_radioUrl)
                    : _toggleRadio,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                child: Tooltip(
                  message: (kIsWeb || defaultTargetPlatform == TargetPlatform.windows)
                      ? 'Abrir emisora en el navegador (reproducción externa)'
                      : (_isPlaying ? 'Pausar' : 'Reproducir'),
                  child: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Texto de descarga
              const Text(
                'Descarga nuestra aplicación móvil para tu teléfono',
                style: TextStyle(color: Colors.white, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              // URL visible y clickeable
              GestureDetector(
                onTap: () => _launchURL('https://aplicaciones.tustreaming.co/home/5418df5cbbaecee3'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'https://aplicaciones.tustreaming.co/home/5418df5cbbaecee3',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Redes sociales
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => _launchURL('https://wa.me/message/2GQNHJ5JNZAWI1'),
                    child: Image.asset(
                      'lib/assets/icons/whatsapp.png',
                      width: 48,
                      height: 48,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.chat, color: Colors.white, size: 32);
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: () => _launchURL('https://www.instagram.com/emisoraluxdei1260am?igsh=dzg4ZnR4dWUwZnE5'),
                    child: Image.asset(
                      'lib/assets/icons/instagram.png',
                      width: 48,
                      height: 48,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.camera_alt, color: Colors.white, size: 32);
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: () => _launchURL('https://www.facebook.com/share/1MsYCc8pqE/?mibextid=wwXIfr'),
                    child: Image.asset(
                      'lib/assets/icons/facebook.png',
                      width: 48,
                      height: 48,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.facebook, color: Colors.white, size: 32);
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: () => _launchURL('https://www.tiktok.com/@luxdei1260?_t=ZS-90lc2dfwqKD&_r=1'),
                    child: Image.asset(
                      'lib/assets/icons/tiktok.png',
                      width: 48,
                      height: 48,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.music_note, color: Colors.white, size: 32);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Derechos reservados
              const Text(
                '@ Todos los derechos reservados a la emisora LuxDei',
                style: TextStyle(color: Color.fromARGB(179, 0, 0, 0), fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
