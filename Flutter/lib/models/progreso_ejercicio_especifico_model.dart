class progreso_ejercicio_especifico_model {
  final DateTime fecha;
  final double unRMEstimado;
  final double peso;
  final String faseCiclo;

  progreso_ejercicio_especifico_model({
    required this.fecha,
    required this.unRMEstimado,
    required this.peso,
    required this.faseCiclo,
  });

  factory progreso_ejercicio_especifico_model.fromJson(Map<String, dynamic> json) {
    // 🔍 Buscamos el 1RM probando diferentes nomenclaturas comunes del DTO
    var rawRM = json['unRMEstimado'] ??
        json['unRmestinado'] ??
        json['unrmEstimado'] ??
        json['unRmeStimado'] ??
        0.0;

    return progreso_ejercicio_especifico_model(
      fecha: json['fecha'] != null
          ? DateTime.parse(json['fecha'].toString())
          : DateTime.now(),
      unRMEstimado: double.tryParse(rawRM.toString()) ?? 0.0,
      peso: double.tryParse((json['peso'] ?? 0.0).toString()) ?? 0.0,
      faseCiclo: (json['faseCiclo'] ?? 'FOLICULAR').toString().toUpperCase(),
    );
  }
}