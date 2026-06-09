import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'registro_screen.dart';

/// Pantalla de bienvenida principal de la aplicación **CycleFit**.
///
/// Esta vista actúa como el punto de entrada para usuarios no autenticados,
/// mostrando un diseño de marca y opciones para [login_screen] o [registro_screen].
class home_screen extends StatelessWidget {
  /// Constructor básico para inicializar la pantalla de inicio.
  const home_screen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fondo con un degradado sutil blanquecino/rosado
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF9FF), Color(0xFFFDF2FD)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Barra superior (Logo y Botón Iniciar Sesión)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.fitness_center, color: Colors.purple[700], size: 28),
                        const SizedBox(width: 8),
                        Text(
                          "FitCycle",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple[900],
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const login_screen()),
                        );
                      },
                      child: const Text(
                        "Iniciar sesión",
                        style: TextStyle(color: Colors.purple, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Logo central
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.fitness_center, color: Colors.purple[600]),
                      const SizedBox(width: 12),
                      const Icon(Icons.nightlight_round, color: Colors.pinkAccent),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Textos principales
                Text(
                  "Entrena con tu ciclo",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[900],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Optimiza tus entrenamientos de fuerza según las fases de tu ciclo menstrual",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.purple[700]?.withOpacity(0.8),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 40),

                // Tarjeta de caracteristicas
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildFeatureCard(
                          icon: Icons.trending_up,
                          iconColor: Colors.purple,
                          bgColor: const Color(0xFFF3E5F5),
                          title: "Sugerencias personalizadas",
                          description: "Recibe recomendaciones de entrenamiento adaptadas a tu fase del ciclo",
                        ),
                        const SizedBox(height: 16),
                        _buildFeatureCard(
                          icon: Icons.fitness_center,
                          iconColor: Colors.pinkAccent,
                          bgColor: const Color(0xFFFCE4EC),
                          title: "Registro detallado",
                          description: "Registra ejercicios, series, repeticiones y peso de forma sencilla",
                        ),
                        const SizedBox(height: 16),
                        _buildFeatureCard(
                          icon: Icons.calendar_month_rounded,
                          iconColor: Colors.deepPurpleAccent,
                          bgColor: const Color(0xFFEDE7F6),
                          title: "Seguimiento completo",
                          description: "Visualiza tu progreso y cómo se relaciona con tu ciclo",
                        ),
                      ],
                    ),
                  ),
                ),

                // Botón de 'Comenzar ahora' (Registro)
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF9C27B0), Color(0xFFE91E63)], // Degradado de Morado a Rosa
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.pink.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const registro_screen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.auto_awesome, color: Colors.white),
                    label: const Text(
                      "Comenzar ahora",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget auxiliar para no repetir código creando tarjetas
  Widget _buildFeatureCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purple.withOpacity(0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple[900]),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}