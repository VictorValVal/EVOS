import 'package:evos/models/exercise.dart';
import 'package:evos/models/workout_log.dart';
import 'package:evos/services/workout_service.dart';
import 'package:evos/widgets/progress_chart.dart';
import 'package:flutter/material.dart';

class ExerciseDetailProgressScreen extends StatelessWidget {
  final Exercise exercise;

  const ExerciseDetailProgressScreen({
    super.key,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {
    final WorkoutService workoutService = WorkoutService();

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
      ),
      body: StreamBuilder<List<WorkoutLog>>(
        stream: workoutService.getLogsByExercise(exercise.id),
        builder: (context, snapshot) {
          final logs = snapshot.data ?? [];

          if (logs.isEmpty) {
            return const Center(
              child: Text('Aún no hay registros para este ejercicio.'),
            );
          }

          final maxWeightValues = logs.map((log) => log.maxWeight).toList();

          final totalRepsValues = logs
              .map((log) => log.totalRepetitions.toDouble())
              .toList();

          final volumeValues = logs.map((log) => log.totalVolume).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ProgressChart(
                values: maxWeightValues,
                title: 'Peso máximo usado',
              ),

              const SizedBox(height: 20),

              ProgressChart(
                values: totalRepsValues,
                title: 'Repeticiones totales por sesión',
              ),

              const SizedBox(height: 20),

              ProgressChart(
                values: volumeValues,
                title: 'Volumen total por sesión',
              ),

              const SizedBox(height: 24),

              const Text(
                'Historial',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              ...logs.reversed.map((log) {
                return Card(
                  child: ExpansionTile(
                    leading: const Icon(Icons.fitness_center),
                    title: Text(
                      '${log.sets.length} series · ${log.totalVolume.toStringAsFixed(1)} kg volumen',
                    ),
                    subtitle: Text(
                      '${log.date.day}/${log.date.month}/${log.date.year}',
                    ),
                    children: log.sets.asMap().entries.map((entry) {
                      final index = entry.key;
                      final set = entry.value;

                      return ListTile(
                        title: Text('Serie ${index + 1}'),
                        subtitle: Text(
                          '${set.weight.toStringAsFixed(1)} kg x ${set.repetitions} reps',
                        ),
                      );
                    }).toList(),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}