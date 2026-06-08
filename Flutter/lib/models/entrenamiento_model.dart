class entrenamiento_model {
  final int? id;
  final int idUsuario;
  final String idEjercicioExterno;
  final String nombreEjercicio;
  final int? idRutina;
  final String? nombreRutina;
  final int series;
  final int repeticiones;
  final double peso;
  final String faseCiclo;
  final DateTime? fecha;
  final bool esFrontal;
  final String musculoTrabajado;

  entrenamiento_model({
    this.id,
    required this.idUsuario,
    required this.idEjercicioExterno,
    required this.nombreEjercicio,
    this.idRutina,
    this.nombreRutina,
    required this.series,
    required this.repeticiones,
    required this.peso,
    required this.faseCiclo,
    this.fecha,
    required this.esFrontal,
    required this.musculoTrabajado,
  });

  // Convierte el objeto a formato JSON para enviarlo a Spring Boot (POST)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'idUsuario': idUsuario,
      'idEjercicioExterno': idEjercicioExterno,
      'nombreEjercicio': nombreEjercicio,
      if (idRutina != null) 'idRutina': idRutina,
      if (nombreRutina != null) 'nombreRutina': nombreRutina,
      'series': series,
      'repeticiones': repeticiones,
      'peso': peso,
      'faseCiclo': faseCiclo,
      if (fecha != null) 'fecha': fecha!.toIso8601String(),
      "esFrontal": esFrontal,
      "musculoTrabajado": musculoTrabajado,
    };
  }

  // Mapea el JSON que nos responde Spring Boot a un objeto de Flutter (GET) para el historial
  factory entrenamiento_model.fromJson(Map<String, dynamic> json) {
    return entrenamiento_model(
      id: json['id'],
      idUsuario: json['idUsuario'],
      idEjercicioExterno: json['idEjercicioExterno'].toString(),
      nombreEjercicio: json['nombreEjercicio'] ?? '',
      idRutina: json['idRutina'],
      nombreRutina: json['nombreRutina'],
      series: json['series'] ?? 0,
      repeticiones: json['repeticiones'] ?? 0,
      peso: (json['peso'] as num).toDouble(),
      faseCiclo: json['faseCiclo'] ?? 'FOLICULAR', // Si no tiene info, se pone por defecto folicular
      fecha: json['fecha'] != null ? DateTime.parse(json['fecha']) : null,
      esFrontal: json['esFrontal'] ?? determinarEsFrontal(json['musculoTrabajado'] ?? ''),
      musculoTrabajado: json['musculoTrabajado'] ?? 'Desconocido',

    );
  }
  // 💡 FUNCIÓN AUXILIAR: Clasifica automáticamente si el músculo es frontal o posterior
  static bool determinarEsFrontal(String musculo) {
    switch (musculo.toLowerCase().trim()) {
      case 'quads':
      case 'pectorals':
      case 'biceps':
      case 'abs':
      case 'chest':
      case 'cuádriceps':
      case 'pecho':
      case 'abdominales':
        return true;
      case 'glutes':
      case 'hamstrings':
      case 'lats':
      case 'triceps':
      case 'calves':
      case 'back':
      case 'glúteos':
      case 'femorales':
      case 'espalda':
      case 'gemelos':
        return false;
      default:
        return true; // Por defecto frontal ante la duda
    }
  }
}