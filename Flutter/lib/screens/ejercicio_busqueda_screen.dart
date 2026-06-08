import 'package:flutter/material.dart';

import '../models/ejercicios_model.dart';
import '../services/exercise_service.dart';
import '../widget/exercise_card_widget.dart';

class ejercicio_busqueda_screen extends StatefulWidget {
  final Map<String, dynamic> usuarioDatos;
  const ejercicio_busqueda_screen({super.key, required this.usuarioDatos});

  @override
  State<ejercicio_busqueda_screen> createState() =>
      _ejercicio_busqueda_screenState();
}

class _ejercicio_busqueda_screenState
    extends State<ejercicio_busqueda_screen> {

  final exercise_service _service = exercise_service();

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

  String? selectedMuscle;
  Future<List<Exercise>>? futureExercises;

  @override
  void initState() {
    super.initState();
  }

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
      // MODIFICADO: Color de fondo corporativo suave
      backgroundColor: const Color(0xFFFBF8FF),
      appBar: AppBar(
        // MODIFICADO: Estilo limpio del AppBar acorde al resto de pantallas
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

          // =========================
          // SELECTOR MUSCULO
          // =========================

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
                  // MODIFICADO: Color de la pista en tono lila armónico
                  hint: const Text(
                    'Elige el músculo que deseas trabajar',
                    style: TextStyle(color: Color(0xFFB39DDB)),
                  ),

                  items: muscles.map((muscle) {
                    return DropdownMenuItem(
                      value: muscle,
                      child: Text(
                        muscle.toUpperCase(),
                        // MODIFICADO: Elementos del menú en violeta oscuro destacado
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

          // =========================
          // LISTA DE EJERCICIOS
          // =========================

          Expanded(
            child: futureExercises == null
                ? const Center(
              child: Text(
                'Elige un músculo arriba para ver los ejercicios sugeridos',
                // MODIFICADO: Texto de sugerencia estilizado en gris lila neutro
                style: TextStyle(fontSize: 15, color: Color(0xFFBCAECB)),
                textAlign: TextAlign.center,
              ),
            )
                : FutureBuilder<List<Exercise>>(
              future: futureExercises,
              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    // MODIFICADO: Indicador de carga sincronizado en púrpura corporativo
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
                  // MODIFICADO: Colores del RefreshIndicator integrados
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