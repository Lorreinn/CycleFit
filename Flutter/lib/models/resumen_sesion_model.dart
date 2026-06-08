//Este modelo guardará los datos analíticos inmediatos que devuelve el servidor al pulsar el cierre del entrenamiento.

class ResumenSesion {
  final double cambioFuerzaPromedio;
  final int ejerciciosConBajada;
  final int ejerciciosConSubida;
  final String faseCiclo;
  final String mensajeInsight;

  ResumenSesion({
    required this.cambioFuerzaPromedio,
    required this.ejerciciosConBajada,
    required this.ejerciciosConSubida,
    required this.faseCiclo,
    required this.mensajeInsight,
  });

  factory ResumenSesion.fromJson(Map<String, dynamic> json) {
    return ResumenSesion(
      cambioFuerzaPromedio: (json['cambioFuerzaPromedio'] as num).toDouble(),
      ejerciciosConBajada: json['ejerciciosConBajada'] ?? 0,
      ejerciciosConSubida: json['ejerciciosConSubida'] ?? 0,
      faseCiclo: json['faseCiclo'] ?? '',
      mensajeInsight: json['mensajeInsight'] ?? '',
    );
  }
}