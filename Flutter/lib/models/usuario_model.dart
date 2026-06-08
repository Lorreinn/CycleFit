//Clase para manejar los datos de los usuarios en la app

class Usuario {
  final int? id;
  final String nombre;
  final String apellidos;
  final String email;
  final String password;
  final int duracionCiclo;
  final String fechaUltimoPeriodo; // Formato AAAA-MM-DD

  Usuario({
    this.id,
    required this.nombre,
    required this.apellidos,
    required this.email,
    required this.password,
    required this.duracionCiclo,
    required this.fechaUltimoPeriodo,
  });

  // Convierte un objeto de Flutter a un mapa JSON para enviarlo a Spring Boot
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'apellidos': apellidos,
      'email': email,
      'password': password,
      'duracionCiclo': duracionCiclo,
      'fechaUltimoPeriodo': fechaUltimoPeriodo,
    };
  }
}