import 'package:flutter/material.dart';
import '../models/entrenamiento_model.dart';
import '../models/ejercicios_model.dart';
import '../services/entrenamiento_service.dart';
import '../widget/muscle_svg_widget.dart';

/// Pantalla que expone la información extendida y minuciosa de un [ejercicios_model] en particular.
///
/// Además, permite a la usuaria registrar una serie completada (peso, repeticiones) directamente en el diario.
class ejercicio_detalle_screen extends StatelessWidget {
  /// Instancia del modelo con las propiedades del ejercicio a dibujar.
  final ejercicios_model exercise;
  /// Colección informativa de la sesión de la usuaria.
  final Map<String, dynamic> usuarioDatos;
  /// Instancia única del servicio encargado del diario de entrenamientos.
  final entrenamiento_service _diarioService = entrenamiento_service();

  /// Despliega una hoja modal inferior (`BottomSheet`) con entradas numéricas
  /// preparadas para capturar las métricas de entrenamiento (series, repeticiones y kilajes).
  ejercicio_detalle_screen({
    super.key,
    required this.exercise,
    required this.usuarioDatos,
  });

  // METODO AUXILIAR: Muestra el formulario para registrar la serie
  void _mostrarFormularioRegistro(BuildContext context) {
    final seriesController = TextEditingController(text: "1");
    final repsController = TextEditingController(text: "10");
    final pesoController = TextEditingController(text: "0.0");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que el teclado no tape el formulario
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, // Eleva el sheet si sale el teclado
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Registrar Serie",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                ),
                const SizedBox(height: 4),
                Text(
                  exercise.name.toUpperCase(),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 20),

                // FILA DE INPUTS NUMÉRICOS
                Row(
                  children: [
                    Expanded(
                      child: _buildInputField(
                        controller: seriesController,
                        label: "Serie Nº",
                        icon: Icons.format_list_numbered,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputField(
                        controller: repsController,
                        label: "Reps",
                        icon: Icons.repeat,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputField(
                        controller: pesoController,
                        label: "Peso (kg)",
                        icon: Icons.scale,
                        isDecimal: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // BOTÓN DE GUARDADO EN BACKEND
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9C27B0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {

                      // Construimos el objeto con un ID de usuario estático temporal (Ej: User 1)
                      final nuevaSerie = entrenamiento_model(
                        idUsuario: 1,
                        idEjercicioExterno: exercise.id,
                        nombreEjercicio: exercise.name,
                        faseCiclo: 'FOLICULAR',
                        series: int.tryParse(seriesController.text) ?? 1,
                        repeticiones: int.tryParse(repsController.text) ?? 10,
                        peso: double.tryParse(pesoController.text) ?? 0.0,
                        // NUEVOS CAMPOS REQUERIDOS:
                        musculoTrabajado: exercise.target, // Usamos el músculo objetivo del modelo
                        esFrontal: true, // Por defecto frontal, o lógica según el músculo
                      );

                      Navigator.pop(context); // Cerramos el formulario inmediatamente

                      // Mandamos el objeto a Spring Boot
                      bool exito = await _diarioService.guardarSerie(nuevaSerie);

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(exito ? "¡Serie guardada en tu diario!" : "Error al conectar con el servidor"),
                            backgroundColor: exito ? Colors.green : Colors.redAccent,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: const Text("Guardar en Diario", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isDecimal = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF7E7495), fontSize: 13),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF9C27B0)),
        filled: true,
        fillColor: const Color(0xFFFBF8FF),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF9C27B0).withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF9C27B0), width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A148C)),
        title: Text(
          exercise.name.toUpperCase(),
          style: const TextStyle(color: Color(0xFF4A148C), fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),

      // BOTÓN FLOTANTE CORPORATIVO PARA DISPARAR EL DIARIO
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4A148C),
        icon: const Icon(Icons.add_task_rounded, color: Colors.white),
        label: const Text("Anotar Serie", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _mostrarFormularioRegistro(context),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: exercise.id,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 30),
                color: Colors.white,
                child: Center(
                  child: muscle_svg_widget(
                    targetMuscle: exercise.target,
                    size: 220,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name.toUpperCase(),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                  ),
                  const SizedBox(height: 20),
                  _buildInfoCard(icon: Icons.sports_gymnastics, title: 'Músculo objetivo', value: exercise.target),
                  const SizedBox(height: 12),
                  _buildInfoCard(icon: Icons.accessibility_new, title: 'Zona corporal', value: exercise.bodyPart),
                  const SizedBox(height: 12),
                  _buildInfoCard(icon: Icons.fitness_center, title: 'Equipamiento', value: exercise.equipment),
                  const SizedBox(height: 24),
                  const Text(
                    'Músculos secundarios',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: exercise.secondaryMuscles.map(
                          (muscle) => Chip(
                        backgroundColor: const Color(0xFFF5EEF8),
                        side: const BorderSide(color: Color(0xFFE8EAF6)),
                        label: Text(
                          muscle.toUpperCase(),
                          style: const TextStyle(color: Color(0xFF4A148C), fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                      ),
                    ).toList(),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Instrucciones paso a paso',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                  ),
                  const SizedBox(height: 12),
                  ...exercise.instructions.asMap().entries.map(
                        (entry) {
                      final index = entry.key;
                      final instruction = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: const Color(0xFF9C27B0),
                              child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(instruction, style: TextStyle(fontSize: 14, height: 1.5, color: Colors.grey.shade800)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 60), // Margen inferior para que el botón flotante no tape contenido
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({required IconData icon, required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        border: Border.all(color: const Color(0xFF9C27B0).withOpacity(0.06), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: const Color(0xFFE91E63)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF7E7495), fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value.toUpperCase(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF4A148C))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}