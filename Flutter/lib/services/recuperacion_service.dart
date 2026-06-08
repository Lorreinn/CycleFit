import 'package:flutter/material.dart';

// Modelo que representa el estado actual de fatiga y descanso de un músculo.

class EstadoMusculo {
  final String nombre;
  final bool esFrontal;
  final double horasRestantes;
  final String faseAsociada;

  EstadoMusculo({
    required this.nombre,
    required this.esFrontal,
    required this.horasRestantes,
    required this.faseAsociada,
  });

  //Lee directamente lo que calcula el Backend
  factory EstadoMusculo.fromJson(Map<String, dynamic> json) {
    return EstadoMusculo(
      nombre: json['nombre'] ?? '',
      esFrontal: json['esFrontal'] ?? true,
      // Leemos el valor del backend de forma segura convirtiéndolo a double
      horasRestantes: json['horasRestantes'] != null
          ? (json['horasRestantes'] as num).toDouble()
          : 0.0,
      faseAsociada: json['faseAsociada'] ?? 'FOLICULAR',
    );
  }
}

// Servicio encargado de la lógica matemática de recuperación según el ciclo hormonal.
class RecuperacionService {
  // Configuración de tiempos base en horas
  static const double basePrimario = 48.0;
  static const double baseSecundario = 24.0;

  //Retorna el color característico asociado a cada fase hormonal del ciclo.
  static Color obtenerColorPorFaseHormonal(String fase) {
    switch (fase.toUpperCase()) {
      case 'MENSTRUAL':
        return const Color(0xFF1E88E5); // Azul
      case 'FOLICULAR':
        return const Color(0xFF9C27B0); // Morado
      case 'OVULATORIA':
        return const Color(0xFFFF4081); // Rosa
      case 'LUTEA':
        return const Color(0xFFF57C00); // Naranja
      default:
        return Colors.grey;
    }
  }

  // Calcula las horas totales de recuperación iniciales aplicando el multiplicador hormonal.
  static double calcularHorasTotalesIniciales({required String fase, required bool esPrimario}) {
    double horasBase = esPrimario ? basePrimario : baseSecundario;
    double multiplicador = 1.0;

    switch (fase.toUpperCase()) {
      case 'MENSTRUAL':
        multiplicador = 1.2; // +20% de tiempo
        break;
      case 'FOLICULAR':
      case 'OVULATORIA':
        multiplicador = 1.0; // Tiempo estándar (óptimo)
        break;
      case 'LUTEA':
        multiplicador = 1.4; // +40% de tiempo (más lento)
        break;
    }
    return horasBase * multiplicador;
  }

  //Calcula cuántas horas reales quedan restando el tiempo transcurrido
  //desde que se realizó el entrenamiento hasta el momento actual.
  static double calcularHorasRestantesReales(DateTime fechaEntrenamiento, String fase, bool esPrimario) {
    double horasTotalesNecesarias = calcularHorasTotalesIniciales(fase: fase, esPrimario: esPrimario);

    // Calculamos la diferencia en horas (con decimales) entre el entrenamiento y ahora
    final diferenciaHoras = DateTime.now().difference(fechaEntrenamiento).inMinutes / 60.0;

    double restantes = horasTotalesNecesarias - diferenciaHoras;

    // Si ya pasó más tiempo del necesario, retorna 0 (ya está recuperado)
    return restantes < 0 ? 0 : restantes;
  }
}