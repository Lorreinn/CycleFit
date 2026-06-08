// Acepta el día del ciclo real del usuario y calcula cualquier fecha de forma dinámica
class ciclo_simulado_helper {
  // Calcula la fase exacta para cualquier día del calendario basándose en el estado real de la usuaria hoy
  static String calcularFaseParaFecha({
    required DateTime fechaObjetivo,
    required int diaCicloHoy,
    int duracionCiclo = 28,
  }) {
    // Normalizamos las fechas a la medianoche para evitar desfases por horas/minutos
    DateTime hoyLimpio = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    DateTime fechaObjLimpia = DateTime(fechaObjetivo.year, fechaObjetivo.month, fechaObjetivo.day);

    // Calculamos cuántos días de diferencia hay entre hoy y la celda del calendario
    int diferenciaDias = fechaObjLimpia.difference(hoyLimpio).inDays;

    // Proyectamos el día del ciclo sumando/restando la diferencia de días
    int diaDelCicloTarget = (diaCicloHoy - 1 + diferenciaDias) % duracionCiclo;

    // Corrección para evitar números negativos en Dart en fechas pasadas
    if (diaDelCicloTarget < 0) {
      diaDelCicloTarget += duracionCiclo;
    }
    diaDelCicloTarget += 1; // Volvemos a base 1

    // Distribucion de los dias asociada con UsuarioService
    if (diaDelCicloTarget <= 5) {
      return 'MENSTRUAL';
    } else if (diaDelCicloTarget <= 13) {
      return 'FOLICULAR';
    } else if (diaDelCicloTarget <= 15) {
      return 'OVULATORIA';
    } else {
      return 'LUTEA';
    }
  }
}