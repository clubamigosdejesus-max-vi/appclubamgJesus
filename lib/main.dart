import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/theme/app_theme.dart';
import 'data/services/api_client.dart';
import 'data/services/auth_service.dart';
import 'data/services/publicaciones_service.dart';
import 'data/services/aportes_service.dart';
import 'data/services/juegos_service.dart';
import 'providers/auth_provider.dart';
import 'providers/publicaciones_provider.dart';
import 'providers/aportes_provider.dart';
import 'presentation/auth/login_page.dart';
import 'presentation/auth/register_page.dart';
import 'presentation/home/home_page.dart';
import 'presentation/aportes/aportes_page.dart';
import 'presentation/publicaciones/publicaciones_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  final apiClient = await ApiClient.create();
  final authService = AuthService(apiClient);
  final publicacionesService = PublicacionesService(apiClient);
  final aportesService = AportesService(apiClient);
  final juegosService = JuegosService(apiClient);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => PublicacionesProvider(publicacionesService)),
        ChangeNotifierProvider(create: (_) => AportesProvider(aportesService)),
        // agrega otros providers
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Club Amigos',
      theme: appTheme,
      initialRoute: '/',
      routes: {
        '/': (_) => LoginPage(),
        '/register': (_) => RegisterPage(),
        '/home': (_) => HomePage(),
        '/publicaciones': (_) => PublicacionesPage(),
        '/aportes': (_) => AportesPage(),
      },
    );
  }
}
