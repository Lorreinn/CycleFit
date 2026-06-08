
//Este archivo gestionará las plantillas fijas que se guardarán en el perfil de la usuaria.
class rutina_model {
  final int? id;
  final int idUsuario;
  final String nombre;
  final List<RutinaEjercicio> ejercicios;

  rutina_model({
    this.id,
    required this.idUsuario,
    required this.nombre,
    required this.ejercicios,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'idUsuario': idUsuario,
      'nombre': nombre,
      'ejercicios': ejercicios.map((e) => e.toJson()).toList(),
    };
  }

  factory rutina_model.fromJson(Map<String, dynamic> json) {
    return rutina_model(
      id: json['id'],
      idUsuario: json['idUsuario'] ?? 1,
      nombre: json['nombre'] ?? '',
      ejercicios: json['ejercicios'] != null
          ? (json['ejercicios'] as List)
          .map((e) => RutinaEjercicio.fromJson(e))
          .toList()
          : [],
    );
  }
}

class RutinaEjercicio {
  final int? id;
  final String idEjercicioExterno;
  final String nombreEjercicio;
  final int series;
  final int repeticiones;
  final double peso;

  RutinaEjercicio({
    this.id,
    required this.idEjercicioExterno,
    required this.nombreEjercicio,
    required this.series,
    required this.repeticiones,
    required this.peso,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'idEjercicioExterno': idEjercicioExterno,
      'nombreEjercicio': nombreEjercicio,
      'series': series,
      'repeticiones': repeticiones,
      'peso': peso,
    };
  }

  factory RutinaEjercicio.fromJson(Map<String, dynamic> json) {
    return RutinaEjercicio(
      id: json['id'],
      idEjercicioExterno: json['idEjercicioExterno'] ?? '',
      nombreEjercicio: json['nombreEjercicio'] ?? '',
      series: json['series'] ?? 0,
      repeticiones: json['repeticiones'] ?? 0,
      peso: (json['peso'] as num).toDouble(),
    );
  }
}