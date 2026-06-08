import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ejercicios_model.dart';

class exercise_service {

  // =========================
  // CONFIGURACIÓN API
  // =========================

  static const String _baseUrl =
      'https://exercisedb.p.rapidapi.com';

  static const String _apiKey =
      '461c8773ecmshf6bd283471c7b3ep1bdf4ajsn7cbd76fd7742';

  static const Map<String, String> _headers = {
    'X-RapidAPI-Key': _apiKey,
    'X-RapidAPI-Host': 'exercisedb.p.rapidapi.com',
  };

  // =========================
  // OBTENER TODOS LOS EJERCICIOS
  // =========================

  Future<List<Exercise>> getAllExercises({
    int limit = 20,
    int offset = 0,
  }) async {

    try {

      final uri = Uri.parse(
        '$_baseUrl/exercises'
            '?limit=$limit'
            '&offset=$offset',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {

        final List data = jsonDecode(response.body);

        return data
            .map((json) => Exercise.fromJson(json))
            .toList();

      } else {
        throw Exception(
          'Error obteniendo ejercicios: ${response.statusCode}',
        );
      }

    } catch (e) {
      throw Exception(
        'Error de conexión: $e',
      );
    }
  }

  // =========================
  // BUSCAR POR MÚSCULO
  // Ejemplo:
  // biceps
  // chest
  // shoulders
  // quadriceps
  // =========================

  Future<List<Exercise>> getExercisesByMuscle(
      String muscle,
      ) async {

    try {

      final uri = Uri.parse(
        '$_baseUrl/exercises/target/$muscle',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {

        final List data = jsonDecode(response.body);

        return data
            .map((json) => Exercise.fromJson(json))
            .toList();

      } else {
        throw Exception(
          'Error buscando ejercicios por músculo',
        );
      }

    } catch (e) {
      throw Exception(
        'Error de conexión: $e',
      );
    }
  }

  // =========================
  // BUSCAR POR BODY PART
  // Ejemplo:
  // chest
  // back
  // upper legs
  // =========================

  Future<List<Exercise>> getExercisesByBodyPart(
      String bodyPart,
      ) async {

    try {

      final uri = Uri.parse(
        '$_baseUrl/exercises/bodyPart/$bodyPart',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {

        final List data = jsonDecode(response.body);

        return data
            .map((json) => Exercise.fromJson(json))
            .toList();

      } else {
        throw Exception(
          'Error buscando ejercicios por body part',
        );
      }

    } catch (e) {
      throw Exception(
        'Error de conexión: $e',
      );
    }
  }

  // =========================
  // BUSCAR POR NOMBRE
  // =========================

  Future<List<Exercise>> searchExercises(
      String query,
      ) async {

    try {

      final uri = Uri.parse(
        '$_baseUrl/exercises/name/$query',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {

        final List data = jsonDecode(response.body);

        return data
            .map((json) => Exercise.fromJson(json))
            .toList();

      } else {
        throw Exception(
          'Error buscando ejercicios',
        );
      }

    } catch (e) {
      throw Exception(
        'Error de conexión: $e',
      );
    }
  }

  // =========================
  // OBTENER EJERCICIO POR ID
  // =========================

  Future<Exercise> getExerciseById(
      String id,
      ) async {

    try {

      final uri = Uri.parse(
        '$_baseUrl/exercises/exercise/$id',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        return Exercise.fromJson(data);

      } else {
        throw Exception(
          'Error obteniendo ejercicio',
        );
      }

    } catch (e) {
      throw Exception(
        'Error de conexión: $e',
      );
    }
  }

  // =========================
  // OBTENER LISTA DE MÚSCULOS
  // =========================

  Future<List<String>> getTargetMuscles() async {

    try {

      final uri = Uri.parse(
        '$_baseUrl/exercises/targetList',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {

        final List data = jsonDecode(response.body);

        return data
            .map((e) => e.toString())
            .toList();

      } else {
        throw Exception(
          'Error obteniendo músculos',
        );
      }

    } catch (e) {
      throw Exception(
        'Error de conexión: $e',
      );
    }
  }

  // =========================
  // OBTENER EQUIPAMIENTO
  // =========================

  Future<List<String>> getEquipments() async {

    try {

      final uri = Uri.parse(
        '$_baseUrl/exercises/equipmentList',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {

        final List data = jsonDecode(response.body);

        return data
            .map((e) => e.toString())
            .toList();

      } else {
        throw Exception(
          'Error obteniendo equipamientos',
        );
      }

    } catch (e) {
      throw Exception(
        'Error de conexión: $e',
      );
    }
  }
}