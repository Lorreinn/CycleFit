
class informe_global_model {
  final String fase;
  final double rendimientoRelativoPercentage;
  final String mensajeInsight;

  informe_global_model({
    required this.fase,
    required this.rendimientoRelativoPercentage,
    required this.mensajeInsight,
  });

  factory informe_global_model.fromJson(Map<String, dynamic> json) {
    return informe_global_model(
      fase: json['fase'] ?? 'DESCONOCIDA',
      // Mapeo seguro del double de Spring Boot
      rendimientoRelativoPercentage: (json['rendimientoRelativoPercentage'] as num? ?? 0.0).toDouble(),
      mensajeInsight: json['mensajeInsight'] ?? '',
    );
  }
}