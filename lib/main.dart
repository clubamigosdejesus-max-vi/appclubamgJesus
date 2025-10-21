import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'data/services/api_client.dart';
import 'data/services/auth_service.dart';
import 'data/services/aportes_service.dart';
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
  final aportesService = AportesService(apiClient);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        ChangeNotifierProvider(create: (_) => PublicacionesProvider()),
        ChangeNotifierProvider(create: (_) => AportesProvider(aportesService)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final GoRouter router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/', builder: (context, state) =>  LoginPage()),
       GoRoute(path: '/register', builder: (context, state) => const RegisterPage()),
        GoRoute(path: '/home', builder: (context, state) =>  HomePage()),
        GoRoute(path: '/publicaciones', builder: (context, state) =>  PublicacionesPage()),
        GoRoute(path: '/aportes', builder: (context, state) =>  AportesPage()),
      ],
    );

    return MaterialApp.router(
  routerConfig: router,
  title: 'Club Amigos',
  theme: appTheme,
  debugShowCheckedModeBanner: false,
    );
 }
}