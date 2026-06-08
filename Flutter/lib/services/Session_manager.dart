import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

//se encargará de guardar, leer y borrar la sesión:
class session_manager {
  static const String _keyUsuario = 'usuario_sesion';

  // 1. Guardar los datos del usuario tras un login exitoso
  Future<void> guardarSesion(Map<String, dynamic> usuarioDatos) async {
    final prefs = await SharedPreferences.getInstance();

    // Convertimos el mapa a String JSON para poder almacenarlo
    String jsonDatos = jsonEncode(usuarioDatos);
    await prefs.setString(_keyUsuario, jsonDatos);
  }

  // 2. Obtener los datos del usuario guardados
  Future<Map<String, dynamic>?> obtenerSesion() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonDatos = prefs.getString(_keyUsuario);

    if (jsonDatos != null) {
      return jsonDecode(jsonDatos) as Map<String, dynamic>;
    }
    return null; // No hay sesión activa
  }

  // 3. Cerrar sesión (Borrar los datos)
  Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUsuario);
  }
}