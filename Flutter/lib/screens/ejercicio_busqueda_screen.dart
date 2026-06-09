import 'package:flutter/material.dart';

import '../models/ejercicios_model.dart';
import '../services/ejercicio_service.dart';
import '../widget/exercise_card_widget.dart';

/// Interfaz para buscar y filtrar rutinas/ejercicios por grupos musculares específicos.
class ejercicio_busqueda_screen extends StatefulWidget {
  /// Información del contexto del usuario de la sesión actual.
  final Map<String, dynamic> usuarioDatos;
  /// Constructor predeterminado.
  const ejercicio_busqueda_screen({super.key, required this.usuarioDatos});

  @override
  State<ejercicio_busqueda_screen> createState() =>
      _ejercicio_busqueda_screenState();
}

class _ejercicio_busqueda_screenState
    extends State<ejercicio_busqueda_screen> {

  final ejercicio_service _service = ejercicio_service();

// Listado estático de los músculos clave soportados por el motor de búsqueda.
  final List<String> muscles = [
    'biceps',
    'triceps',
    'pectorals',
    'lats',
    'delts',
    'quads',
    'hamstrings',
    'calves',
    'abs',
    'glutes',
  ];

  /// Almacena el músculo que se encuentra activo en el filtro.
  String? selectedMuscle;

  /// Encapsula la promesa de carga de los ejercicios filtrados.
  Future<List<ejercicios_model>>? futureExercises;

  @override
  void initState() {
    super.initState();
  }

  /// Consulta al servicio externo [ejercicio_service] pasándole el identificador del músculo seleccionado.
  void _loadExercises() {
    if (selectedMuscle != null) {
      futureExercises =
          _service.getExercisesByMuscle(selectedMuscle!);
    }
  }

  void _onMuscleChanged(String muscle) {
    setState(() {
      selectedMuscle = muscle;
      _loadExercises();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF8FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A148C)),
        title: const Text(
          'Buscar ejercicios',
          style: TextStyle(color: Color(0xFF4A148C), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: Column(
        children: [


          // ========SELECTOR MUSCULO=========
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
              ),
              decoration: BoxDecoration(
                // MODIFICADO: Bordes adaptados con sutil toque púrpura
                border: Border.all(color: const Color(0xFF9C27B0).withOpacity(0.2), width: 1.5),
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedMuscle,
                  isExpanded: true,
                  hint: const Text(
                    'Elige el músculo que deseas trabajar',
                    style: TextStyle(color: Color(0xFFB39DDB)),
                  ),

                  items: muscles.map((muscle) {
                    return DropdownMenuItem(
                      value: muscle,
                      child: Text(
                        muscle.toUpperCase(),
                        style: const TextStyle(color: Color(0xFF4A148C), fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),

                  onChanged: (value) {
                    if (value != null) {
                      _onMuscleChanged(value);
                    }
                  },
                ),
              ),
            ),
          ),

          // ========LISTA DE EJERCICIOS==========
          Expanded(
            child: futureExercises == null
                ? const Center(
              child: Text(
                'Elige un músculo arriba para ver los ejercicios sugeridos',
                style: TextStyle(fontSize: 15, color: Color(0xFFBCAECB)),
                textAlign: TextAlign.center,
              ),
            )
                : FutureBuilder<List<ejercicios_model>>(
              future: futureExercises,
              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF9C27B0)),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }

                final exercises = snapshot.data ?? [];

                if (exercises.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay ejercicios para este grupo muscular',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return RefreshIndicator(
                  // Colores del RefreshIndicator
                  color: const Color(0xFF9C27B0),
                  backgroundColor: Colors.white,
                  onRefresh: () async {
                    setState(() {
                      _loadExercises();
                    });
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: exercises.length,
                    itemBuilder: (context, index) {
                      return exercise_card_widget(
                        exercise: exercises[index],
                        usuarioDatos: widget.usuarioDatos,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}