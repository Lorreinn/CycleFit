import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/entrenamiento_model.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/entrenamiento_model.dart';
import '../models/resumen_sesion_model.dart';

//Añadimos la lógica de guardado individual de sets y el gatillo de fin de sesión.
class entrenamiento_service {
  static const String _baseUrl = 'http://10.0.2.2:8080/api/entrenamientos';
  static const String _informeUrl = 'http://10.0.2.2:8080/api/informes';

  Future<bool> guardarSerie(entrenamiento_model entrenamiento) async {
    try {
      final bodyJson = jsonEncode(entrenamiento.toJson());
      print("📤 Enviando a API: $bodyJson"); // <-- MIRA ESTO EN LA CONSOLA

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: bodyJson,
      );

      print("📥 Respuesta API: ${response.statusCode} - ${response.body}"); // <-- MIRA EL ERROR AQUÍ

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('❌ Excepción en guardarSerie: $e');
      return false;
    }
  }

  Future<List<entrenamiento_model>> obtenerHistorial(int idUsuario) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/usuario/$idUsuario'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((item) => entrenamiento_model.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // NUEVO: Finalizar rutina y pedir resumen analítico adaptado a su ciclo
  Future<ResumenSesion?> finalizarRutina(int idUsuario, int idRutina) async {
    try {
      final response = await http.get(
        Uri.parse('$_informeUrl/resumen-cierre/usuario/$idUsuario/rutina/$idRutina'),
      );
      if (response.statusCode == 200) {
        return ResumenSesion.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      print('Error al finalizar entrenamiento: $e');
      return null;
    }
  }
}