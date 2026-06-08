import 'package:flutter/material.dart';

class muscle_svg_widget extends StatelessWidget {
  final String targetMuscle;
  final double size;

  const muscle_svg_widget({
    super.key,
    required this.targetMuscle,
    this.size = 100,
  });

  // Mapeo estricto de colores por tipo de músculo
  Color _getMuscleColor(String muscle) {
    final m = muscle.toLowerCase();
    if (m.contains('biceps')) return const Color(0xFF00BCD4); // Cian
    if (m.contains('triceps')) return const Color(0xFF2196F3); // Azul
    if (m.contains('pectoral')) return const Color(0xFF009688); // Verde Esmeralda
    if (m.contains('lats')) return const Color(0xFFFF9800); // Ámbar
    if (m.contains('delts')) return const Color(0xFF673AB7); // Morado
    if (m.contains('quads')) return const Color(0xFFFF5722); // Naranja Oscuro
    if (m.contains('hamstring')) return const Color(0xFFE91E63); // Fucsia
    if (m.contains('calves')) return const Color(0xFF8BC34A); // Verde Lima
    if (m.contains('abs')) return const Color(0xFFFF3D00); // Rojo Coral
    if (m.contains('glutes')) return const Color(0xFF3F51B5); // Índigo

    return const Color(0xFF9C27B0); // Color por defecto (Púrpura Corporativo)
  }

  // Mapeo de diseño del Icono/Path según la zona anatómica
  IconData _getMuscleIconData(String muscle) {
    final m = muscle.toLowerCase();
    if (m.contains('biceps') || m.contains('triceps')) {
      return Icons.fitness_center_rounded; // Brazos
    }
    if (m.contains('pectoral') || m.contains('lats') || m.contains('delts')) {
      return Icons.accessibility_new_rounded; // Torso / Espalda / Hombros
    }
    if (m.contains('abs')) {
      return Icons.toggle_on_rounded; // Abdominales / Core
    }
    if (m.contains('quads') || m.contains('hamstring') || m.contains('glutes')) {
      return Icons.airline_seat_legroom_extra_rounded; // Piernas superiores / Glúteos
    }
    if (m.contains('calves')) {
      return Icons.directions_walk_rounded; // Pantorrillas
    }
    return Icons.accessibility_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final color = _getMuscleColor(targetMuscle);
    final iconData = _getMuscleIconData(targetMuscle);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1), // Fondo liso tintado sutilmente
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Diseño de fondo geométrico simulando un SVG limpio
          Positioned(
            right: -size * 0.1,
            bottom: -size * 0.1,
            child: Icon(
              iconData,
              size: size * 0.8,
              color: color.withOpacity(0.08),
            ),
          ),
          // Icono vectorial principal enfocado
          Icon(
            iconData,
            size: size * 0.45,
            color: color,
          ),
        ],
      ),
    );
  }
}