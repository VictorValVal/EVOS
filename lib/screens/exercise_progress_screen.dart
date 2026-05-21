import 'package:evos/models/exercise.dart';
import 'package:evos/models/workout_log.dart';
import 'package:evos/screens/exercise_detail_progress_screen.dart';
import 'package:evos/services/exercise_service.dart';
import 'package:evos/services/workout_service.dart';
import 'package:evos/widgets/progress_chart.dart';
import 'package:flutter/material.dart';
import 'package:evos/core/app_theme.dart';

class ExerciseProgressScreen extends StatelessWidget {
  const ExerciseProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ExerciseService exerciseService = ExerciseService();
    final WorkoutService workoutService = WorkoutService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progreso por ejercicio'),
      ),
      body: StreamBuilder<List<Exercise>>(
        stream: exerciseService.getExercises(),
        builder: (context, exerciseSnapshot) {
          final exercises = exerciseSnapshot.data ?? [];

          if (exercises.isEmpty) {
            return const Center(
              child: Text('Crea ejercicios primero.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Ejercicios',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Toca una tarjeta para ver todas sus gráficas e historial.',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 16),

              ...exercises.map((exercise) {
                return StreamBuilder<List<WorkoutLog>>(
                  stream: workoutService.getLogsByExercise(exercise.id),
                  builder: (context, logSnapshot) {
                    final logs = logSnapshot.data ?? [];
                    final maxWeightValues =
                        logs.map((log) => log.maxWeight).toList();

                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExerciseDetailProgressScreen(
                                exercise: exercise,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.fitness_center),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      exercise.name,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.info_outline,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ],
                              ),

                              if (exercise.description.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  exercise.description,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],

                              const SizedBox(height: 12),

                              if (logs.isEmpty)
                                const Text(
                                  'Aún no hay registros.',
                                  style: TextStyle(color: Colors.grey),
                                )
                              else
                                ProgressChart(
                                  values: maxWeightValues,
                                  title: 'Peso máximo',
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ],
          );
        },
      ),
    );
  }
}