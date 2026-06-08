
//modelo que estructurará los datos que enviaremos al backend de Spring Boot.
class sintomas_model {
  final String idUsuario;
  final DateTime fecha;
  final String animo;
  final int nivelEnergia; // Escala del 1 al 5
  final List<String> sintomas;

  sintomas_model({
    required this.idUsuario,
    required this.fecha,
    required this.animo,
    required this.nivelEnergia,
    required this.sintomas,
  });

  Map<String, dynamic> toJson() {
    return {
      'idUsuario': idUsuario,
      'fecha': fecha.toIso8601String().split('T')[0], //  fecha YYYY-MM-DD
      'animo': animo,
      'nivelEnergia': nivelEnergia,
      'sintomas': sintomas,
    };

  }
  factory sintomas_model.fromJson(Map<String, dynamic> json) {
    return sintomas_model(
      idUsuario: (json['idUsuario'] ?? '').toString(),
      fecha: json['fecha'] != null ? DateTime.parse(json['fecha'].toString()) : DateTime.now(),
      animo: json['animo'] ?? 'NEUTRAL',
      nivelEnergia: json['nivelEnergia'] ?? 3,
      sintomas: List<String>.from(json['sintomas'] ?? []),
    );
  }
}