import 'package:flutter/material.dart';
import 'package:prueba/screens/home_screen.dart';
import 'package:prueba/screens/login_screen.dart';
import 'package:prueba/services/Session_manager.dart';
import 'screens/registro_screen.dart';
import 'package:prueba/screens/dashboard_screen.dart';

void main() async {
  // Asegura que las plataformas nativas estén inicializadas antes de SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();

  // Verificamos si hay una sesión persistida en el dispositivo
  final session = session_manager();
  final Map<String, dynamic>? usuarioGuardado = await session.obtenerSesion();

  runApp(MyApp(usuarioInicial: usuarioGuardado));
}

class MyApp extends StatelessWidget {
  final Map<String, dynamic>? usuarioInicial;

  const MyApp({super.key, this.usuarioInicial});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CycleFit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF4A148C),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A148C)),
        useMaterial3: true,
      ),

      // Si hay datos, va al Dashboard; sino, a la Home de bienvenida.
      home: usuarioInicial != null
          ? dashboard_screen(usuarioDatos: usuarioInicial!)
          : const home_screen(),
    );
  }
}



