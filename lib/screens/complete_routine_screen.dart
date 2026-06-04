import 'package:evos/models/exercise.dart';
import 'package:evos/models/routine.dart';
import 'package:evos/screens/complete_workout_screen.dart';
import 'package:evos/services/exercise_service.dart';
import 'package:evos/services/routine_completion_service.dart';
import 'package:flutter/material.dart';

class CompleteRoutineScreen extends StatefulWidget {
  final Routine routine;
  final DateTime? selectedDate;
  

  const CompleteRoutineScreen({
    super.key,
    required this.routine,
    this.selectedDate,
  });

  @override
  State<CompleteRoutineScreen> createState() => _CompleteRoutineScreenState();
}

class _CompleteRoutineScreenState extends State<CompleteRoutineScreen> {
  final ExerciseService _exerciseService = ExerciseService();
  final RoutineCompletionService _completionService =
      RoutineCompletionService();

  final List<String> _completedExerciseIds = [];
  

  Future<void> _finishRoutine() async {
    await _completionService.completeRoutine(
      routineId: widget.routine.id,
      routineName: widget.routine.name,
      date: widget.selectedDate ?? DateTime.now(),
    );

    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<void> _openExercise(Exercise exercise) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CompleteWorkoutScreen(exercise: exercise),
      ),
    );

    setState(() {
      if (!_completedExerciseIds.contains(exercise.id)) {
        _completedExerciseIds.add(exercise.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.routine.name)),
      body: StreamBuilder<List<Exercise>>(
        stream: _exerciseService.getExercises(),
        builder: (context, snapshot) {
          final allExercises = snapshot.data ?? [];

          final routineExercises = allExercises.where((exercise) {
            return widget.routine.exerciseIds.contains(exercise.id);
          }).toList();

          final completedAll =
              routineExercises.isNotEmpty &&
              _completedExerciseIds.length == routineExercises.length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                completedAll
                    ? 'Rutina lista para finalizar'
                    : 'Completa los ejercicios de la rutina',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              ...routineExercises.map((exercise) {
                final completed = _completedExerciseIds.contains(exercise.id);

                return Card(
                  child: ListTile(
                    leading: Icon(
                      completed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: completed ? Colors.green : null,
                    ),
                    title: Text(exercise.name),
                    subtitle: Text(
                      completed
                          ? 'Completado · Toca para modificar series'
                          : 'Pendiente',
                    ),
                    trailing: Icon(
                      completed ? Icons.edit : Icons.arrow_forward_ios,
                    ),
                    onTap: () => _openExercise(exercise),
                  ),
                );
              }),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: completedAll ? _finishRoutine : null,
                icon: const Icon(Icons.check),
                label: const Text('Marcar rutina como completada'),
              ),
            ],
          );
        },
      ),
    );
  }
}
