import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/rutina_model.dart';

//Implementamos las conexiones de red en Flutter hacia los nuevos endpoints del Backend.
class rutina_service {
  static const String _baseUrl = 'http://10.0.2.2:8080/api/rutinas';

  Future<bool> guardarRutina(rutina_model rutina) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(rutina.toJson()),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('Error guardando rutina: $e');
      return false;
    }
  }

  Future<List<rutina_model>> obtenerRutinas(int idUsuario) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/usuario/$idUsuario'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((item) => rutina_model.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error cargando rutinas: $e');
      return [];
    }
  }
}