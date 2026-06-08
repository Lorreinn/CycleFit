import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prueba/services/recuperacion_service.dart';
import '../models/usuario_model.dart';

// Clase que se conectará al backend (SpringBoot)
// Contiene la lógica de red para conectar
class AuthService {
  // OJO: emulador de Android, 'localhost' se escribe como '10.0.2.2'
  final String baseUrl = "http://10.0.2.2:8080/api/usuarios";

  //------------------------REGISTRO DE USUARIO------------------------------

  // Lógica del registro del usuario. Si es correcto, recogerá los datos introducidos por la usuaria, los mandará al springboot
  // y este los escribirá en la bd
  Future<bool> registrar(Usuario usuario) async {
    final response = await http.post(
      Uri.parse('$baseUrl/registrar'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(usuario.toJson()),
    );

    if (response.statusCode == 200) {
      return true; // Registro con éxito
    } else {
      print("Error en registro: ${response.body}");
      return false;
    }
  }

  //----------------LOGIN DE USUARIO--------------------

  // Recibe las credenciales, las envía a SpringBoot y si es correcto,
  // devuelve un Mapa con los datos del usuario. Si falla, devuelve null.
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {"Content-Type": "application/json"},
        // Enviamos un JSON simple con las credenciales que pide el backend
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        // El servidor nos devuelve el JSON del usuario. Lo transformamos a un Mapa de Dart.
        Map<String, dynamic> usuarioDatos = jsonDecode(response.body);
        return usuarioDatos;
      } else {
        // Código 401 (No autorizado) o cualquier otro error del servidor
        print("Error en login (Servidor): ${response.body}");
        return null;
      }
    } catch (e) {
      // Por si el servidor está apagado o no hay conexión a internet
      print("Error de red en login: $e");
      return null;
    }
  }

  // 20-05-2026------------Agregamos la función para consultar el nuevo ENDPOINT--------------

  // REGISTRAR NUEVO PERIODO
  Future<bool> enviarNuevoPeriodo(String usuarioId, String fechaISO) async {
    try {
      final url = Uri.parse('http://10.0.2.2:8080/api/usuarios/$usuarioId/registrar-periodo');

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({"fecha": fechaISO}), // FORMATO {AAAA/MM/DD}
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Error al registrar periodo en AuthService: $e");
      return false;
    }
  }

  // RECUPERAR FASE ACTUAL
  Future<Map<String, dynamic>?> obtenerFaseActual(String usuarioId) async {
    try {
      final url = Uri.parse('http://10.0.2.2:8080/api/usuarios/$usuarioId/fase-actual');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body); // Retorna el mapa {fase, diaActual, consejo}
      }
    } catch (e) {
      print("Error al conectar con el servidor: $e");
    }
    return null;
  }

  // 01-06-2026------------RECUPERAR DATOS DE LA GRÁFICA DE GLOBAL--------------
  Future<List<dynamic>> obtenerDatosGrafica(String usuarioId, int mes) async {
    try {
      // 💡 Añadimos "/grafica" en la URL exacta de la petición
      final url = Uri.parse('http://10.0.2.2:8080/api/informes/fuerza-ciclo/usuario/$usuarioId/grafica?mes=$mes');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print("Error al conectar con el endpoint de gráficas: $e");
      return [];
    }
  }

  // 📈 02-06-2026------------RECUPERAR HISTORIAL ESPECÍFICO POR EJERCICIO --------------
  Future<List<dynamic>?> obtenerProgresoEspecifico(String usuarioId, String idEjercicio) async {
    try {
      // Ruta adaptada para emparejar con el módulo de informes de progresión del backend
      final url = Uri.parse('http://10.0.2.2:8080/api/informes/progreso-ejercicio/usuario/$usuarioId/ejercicio/$idEjercicio');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return json.decode(response.body) as List<dynamic>;
      }
      print("Error del servidor en obtenerProgresoEspecifico: ${response.statusCode}");
      return [];
    } catch (e) {
      print("Error de red al conectar con el endpoint de progreso de ejercicio: $e");
      return null; // Devolvemos null para que la pantalla sepa que hubo un fallo de red y muestre el botón de reintentar
    }
  }

  // 🌟 04-06-2026------------NUEVO: RECUPERAR EL ÚLTIMO INSIGHT BIO-DEPORTIVO PARA EL DASHBOARD --------------
  Future<Map<String, dynamic>> obtenerUltimoInsight(String usuarioId) async {
    try {
      // 🔄 CAMBIO DE ENDPOINT: Apuntamos a /ultimo-resumen
      final url = Uri.parse('http://10.0.2.2:8080/api/informes/ultimo-resumen/usuario/$usuarioId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final decodedData = json.decode(response.body);

        // Como este endpoint devuelve directamente un Objeto/Mapa {...}
        if (decodedData is Map) {
          return Map<String, dynamic>.from(decodedData);
        }
      }
      return {};
    } catch (e) {
      print("❌ Error crítico en el servicio de Insights: $e");
      return {};
    }
  }

// 🌟 04-06-2026------------ RECUPERAR EL LA FATIGA MUSCULAR --------------

Future<List<EstadoMusculo>> obtenerEstadoMuscular(String usuarioId) async {
  try {
    final url = Uri.parse(
        'http://10.0.2.2:8080/api/informes/estado-muscular/usuario/$usuarioId');
    final response = await http.get(url);

    print("📥 CÓDIGO HTTP BACKEND: ${response.statusCode}");
    print("📥 CUERPO DEL BACKEND: ${response.body}");

    if (response.statusCode == 200) {
      final List<dynamic> decodedData = json.decode(response.body);

// 🔄 MAPEO CRUCIAL: Convertimos cada mapa de JSON en una instancia de EstadoMusculo
      return decodedData.map((item) {
        return EstadoMusculo(
          nombre: item['nombre'] ?? '',
          esFrontal: item['esFrontal'] ?? true,
// Extraemos de forma segura el valor en horas que calculó el Backend en caliente
          horasRestantes: item['horasRestantes'] != null
              ? (item['horasRestantes'] as num).toDouble()
              : 0.0,
          faseAsociada: item['faseAsociada'] ?? 'FOLICULAR',
        );
      }).toList();
    }
    return [];
  } catch (e) {
    print("❌ Error crítico en obtenerEstadoMuscular: $e");
    return [];
  }
}

// ---------------GESTION DEL PERFIL----------------
  Future<Map<String, dynamic>?> actualizarPerfil(int idUsuario, String nuevoEmail, String nuevaPassword) async {
    try {
      final url = Uri.parse('$baseUrl/actualizar/$idUsuario');

      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": nuevoEmail,
          "password": nuevaPassword,
        }),
      );

      if (response.statusCode == 200) {
        // eL Backend devuelve el objeto Usuario actualizado en formato JSON
        final Map<String, dynamic> datosActualizados = jsonDecode(response.body);
        return datosActualizados;
      } else {
        print("Error en el servidor al actualizar perfil: ${response.body}");
        return null;
      }
    } catch (e) {
      print("❌ Error crítico al actualizar perfil: $e");
      return null;
    }
  }

}