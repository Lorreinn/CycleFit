import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/ejercicios_model.dart';
import '../models/rutina_model.dart';
import '../services/Session_manager.dart';
import '../services/rutina_service.dart';
import '../screens/ejercicio_detalle_screen.dart';

// Vamos a añadir un botón con el icono + elegantemente integrado en el extremo derecho de la tarjeta.
class exercise_card_widget extends StatelessWidget {
  final Exercise exercise;
  final Map<String, dynamic> usuarioDatos;
  final rutina_service _rutinaService = rutina_service();

  exercise_card_widget({
    super.key,
    required this.exercise,
    required this.usuarioDatos,
  });

  // METODO: Muestra el diálogo para añadir el ejercicio a una rutina permanentemente
  Future<void> _mostrarDialogoAgregarRutina(BuildContext context) async {
    // 1. Recuperamos el ID del usuario de manera dinámica y segura desde el mapa o el manager
    final manager = session_manager();
    final sesion = await manager.obtenerSesion();

    // Intentamos buscar el ID en el mapa recibido por constructor o en SharedPreferences como respaldo
    int userId = int.tryParse((usuarioDatos['id'] ??
        usuarioDatos['idUsuario'] ??
        usuarioDatos['id_usuario'] ??
        sesion?['id'] ??
        sesion?['idUsuario'] ??
        '0').toString()) ?? 0;

    // Prevención de errores real si la sesión de verdad está vacía
    if (userId == 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error: No se pudo verificar la sesión activa.")),
        );
      }
      return;
    }

    final seriesController = TextEditingController(text: "3");
    final repsController = TextEditingController(text: "10");
    final pesoController = TextEditingController(text: "0.0");
    final nombreRutinaController = TextEditingController();

    List<rutina_model> rutinasExistentes = [];
    bool cargandoRutinas = true;

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {

            // Lanzamos la carga si es la primera vez que se renderiza el diálogo
            if (cargandoRutinas) {
              _rutinaService.obtenerRutinas(userId).then((lista) {
                if (context.mounted) {
                  setDialogState(() {
                    rutinasExistentes = lista;
                    cargandoRutinas = false; // Cambiamos el estado reactivamente
                  });
                }
              });
            }

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                "AGREGAR A RUTINA",
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A148C), fontSize: 16),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Crear una nueva rutina:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: nombreRutinaController,
                        decoration: InputDecoration(
                          hintText: "Ej. Rutina de Pierna Lunes",
                          isDense: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Sección de configuración de las series por defecto
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: seriesController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: "Series", isDense: true),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: repsController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: "Reps", isDense: true),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: pesoController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(labelText: "Kilos", isDense: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      const Text("O seleccionar una existente:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54)),
                      const SizedBox(height: 6),

                      // Renderizado condicional basado en la carga asíncrona
                      cargandoRutinas
                          ? const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator(color: Color(0xFF4A148C))))
                          : rutinasExistentes.isEmpty
                          ? const Text("No tienes rutinas previas creadas.", style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic))
                          : Container(
                        constraints: const BoxConstraints(maxHeight: 120),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: rutinasExistentes.length,
                          itemBuilder: (context, index) {
                            final r = rutinasExistentes[index];
                            return ListTile(
                              title: Text(r.nombre, style: const TextStyle(fontSize: 13)),
                              trailing: const Icon(Icons.add_circle_outline, color: Color(0xFF9C27B0)),
                              onTap: () {
                                _agregarEjercicioARutinaExistente(r, seriesController, repsController, pesoController);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text("Añadido a la rutina '${r.nombre}' con éxito!"))
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A148C)),
                  onPressed: () async {
                    if (nombreRutinaController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Escribe el nombre de la rutina"))
                      );
                      return;
                    }

                    final nuevoEj = RutinaEjercicio(
                      idEjercicioExterno: exercise.id,
                      nombreEjercicio: exercise.name,
                      series: int.tryParse(seriesController.text) ?? 3,
                      repeticiones: int.tryParse(repsController.text) ?? 10,
                      peso: double.tryParse(pesoController.text) ?? 0.0,
                    );

                    final nuevaRutina = rutina_model(
                      idUsuario: userId, // 🌟 ¡Ahora sí tiene el ID correcto del usuario!
                      nombre: nombreRutinaController.text.trim(),
                      ejercicios: [nuevoEj],
                    );

                    bool exito = await _rutinaService.guardarRutina(nuevaRutina);
                    if (exito && context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Rutina '${nuevaRutina.nombre}' guardada con éxito! 🎉"))
                      );
                    }
                  },
                  child: const Text("Crear Nueva", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _agregarEjercicioARutinaExistente(rutina_model rutina, var sCtrl, var rCtrl, var pCtrl) async {
    final nuevoEj = RutinaEjercicio(
      idEjercicioExterno: exercise.id,
      nombreEjercicio: exercise.name,
      series: int.tryParse(sCtrl.text) ?? 3,
      repeticiones: int.tryParse(rCtrl.text) ?? 10,
      peso: double.tryParse(pCtrl.text) ?? 0.0,
    );
    rutina.ejercicios.add(nuevoEj);
    await _rutinaService.guardarRutina(rutina);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ejercicio_detalle_screen(
              exercise: exercise,
              usuarioDatos: usuarioDatos,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
              child: CachedNetworkImage(
                imageUrl: exercise.gifUrl,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey.shade100,
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                errorWidget: (_, __, ___) => Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.fitness_center, color: Colors.grey),
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4A148C)),
                    ),
                    const SizedBox(height: 6),
                    _buildInfoRow(Icons.sports_gymnastics, exercise.target),
                    const SizedBox(height: 4),
                    _buildInfoRow(Icons.fitness_center, exercise.equipment),
                  ],
                ),
              ),
            ),

            IconButton(
              icon: const Icon(Icons.add_circle, color: Color(0xFF9C27B0), size: 30),
              onPressed: () => _mostrarDialogoAgregarRutina(context),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFFE91E63)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text.toUpperCase(),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}