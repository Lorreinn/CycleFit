import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/sintomas_model.dart';

//El encargado de disparar la petición HTTP POST hacia el servidor local para almacenar el registro del día.
class SintomasService {
  final String baseUrl = "http://10.0.2.2:8080/api/sintomas";

  Future<bool> guardarSintomasDelDia(sintomas_model registro) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: json.encode(registro.toJson()),
      );
      print("📋 Estado HTTP del Servidor: ${response.statusCode}");
      print("📋 Respuesta del Servidor: ${response.body}");

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("❌ Error al guardar síntomas: $e");
      return false;
    }
  }
//Añadimos la petición GET para recuperar el historial de sintomas de la usuaria
  Future<List<sintomas_model>> obtenerHistorial(String idUsuario) async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/usuario/$idUsuario"));
      if (response.statusCode == 200) {
        final List<dynamic> datosRaw = json.decode(utf8.decode(response.bodyBytes));
        return datosRaw.map((json) => sintomas_model.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print("❌ Error al obtener historial de síntomas: $e");
      return [];
    }
  }
}