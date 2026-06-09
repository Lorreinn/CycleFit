import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/ejercicios_model.dart';
import '../services/ejercicio_service.dart';
import 'ejercicio_detalle_screen.dart';
import '../widget/exercise_card_widget.dart';

/// Pantalla encargada de listar de manera categórica múltiples ejercicios.
///
/// Ofrece una navegación rápida para examinar las propiedades base del ejercicio.
class ejercicio_lista_screen extends StatefulWidget {
  /// Datos de la cuenta del usuario.
  final Map<String, dynamic> usuarioDatos;

  /// Constructor con inyección de datos de usuario.
  const ejercicio_lista_screen({
    super.key,
    required this.usuarioDatos,
  });

  @override
  State<ejercicio_lista_screen> createState() =>
      _ejercicio_lista_screenState();
}

class _ejercicio_lista_screenState
    extends State<ejercicio_lista_screen> {

  final ejercicio_service _exerciseService =
  ejercicio_service();

  late Future<List<ejercicios_model>> _futureExercises;

  String selectedMuscle = 'biceps';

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

  @override
  void initState() {
    super.initState();

    _loadExercises();
  }
  /// Carga de manera inicial o refresca el listado de ejercicios basándose en el [selectedMuscle].
  void _loadExercises() {
    _futureExercises =
        _exerciseService
            .getExercisesByMuscle(
          selectedMuscle,
        );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ejercicios',
        ),
      ),

      body: Column(
        children: [


          // =========SELECTOR DE MÚSCULO=============
          Padding(
            padding: const EdgeInsets.all(12),

            child: DropdownButtonFormField<String>(
              value: selectedMuscle,

              decoration: InputDecoration(
                labelText: 'Músculo',
                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),

              items:
              muscles.map((muscle) {

                return DropdownMenuItem(
                  value: muscle,
                  child: Text(muscle),
                );
              }).toList(),

              onChanged: (value) {

                if (value != null) {

                  setState(() {

                    selectedMuscle = value;

                    _loadExercises();
                  });
                }
              },
            ),
          ),


          //========= LISTA ===========

          Expanded(
            child: FutureBuilder<List<ejercicios_model>>(
              future: _futureExercises,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }
                if (snapshot.hasError) {

                  return Center(
                    child: Text(
                      snapshot.error.toString(),
                    ),
                  );
                }
                if (!snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay ejercicios',
                    ),
                  );
                }

                final exercises =
                snapshot.data!;
                return ListView.builder(
                  itemCount: exercises.length,

                  itemBuilder: (
                      context,
                      index,
                      ) {

                    final exercise =
                    exercises[index];

                    return exercise_card_widget(
                      exercise: exercise,
                      usuarioDatos: widget.usuarioDatos,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

//==============TARJETA=============

class ExerciseCard extends StatelessWidget {

  final ejercicios_model exercise;

  const ExerciseCard({
    super.key,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(

      onTap: () {

        Navigator.push(
          context,

          MaterialPageRoute(
            builder:
                (_) => ejercicio_detalle_screen(
              exercise: exercise, usuarioDatos: {},
            ),
          ),
        );
      },

      child: Card(
        margin: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),

        elevation: 4,

        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Row(
            children: [
              Hero(
                tag: exercise.id,

                child: ClipRRect(
                  borderRadius:
                  BorderRadius.circular(12),

                  child: CachedNetworkImage(
                    imageUrl: exercise.gifUrl,

                    width: 120,
                    height: 120,

                    fit: BoxFit.cover,

                    placeholder:
                        (_, __) => const SizedBox(
                      width: 120,
                      height: 120,

                      child: Center(
                        child:
                        CircularProgressIndicator(),
                      ),
                    ),

                    errorWidget:
                        (_, __, ___) =>
                    const SizedBox(
                      width: 120,
                      height: 120,

                      child: Icon(
                        Icons.error,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // ==========INFO============
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name.toUpperCase(),

                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [

                        const Icon(
                          Icons.sports_gymnastics,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            exercise.target,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.fitness_center,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            exercise.equipment,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}