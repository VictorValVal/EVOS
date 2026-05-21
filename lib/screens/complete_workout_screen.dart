import 'package:evos/models/exercise.dart';
import 'package:evos/models/workout_log.dart';
import 'package:evos/services/workout_service.dart';
import 'package:flutter/material.dart';

class CompleteWorkoutScreen extends StatefulWidget {
  final Exercise exercise;

  const CompleteWorkoutScreen({
    super.key,
    required this.exercise,
  });

  @override
  State<CompleteWorkoutScreen> createState() => _CompleteWorkoutScreenState();
}

class _CompleteWorkoutScreenState extends State<CompleteWorkoutScreen> {
  final WorkoutService _workoutService = WorkoutService();

  final List<WorkoutSet> _sets = [
    WorkoutSet(repetitions: 10, weight: 20),
  ];

  void _addSet() {
    final lastSet = _sets.last;

    setState(() {
      _sets.add(
        WorkoutSet(
          repetitions: lastSet.repetitions,
          weight: lastSet.weight,
        ),
      );
    });
  }

  void _removeSet(int index) {
    if (_sets.length == 1) return;

    setState(() {
      _sets.removeAt(index);
    });
  }

  void _updateSet({
    required int index,
    int? repetitions,
    double? weight,
  }) {
    final currentSet = _sets[index];

    setState(() {
      _sets[index] = WorkoutSet(
        repetitions: repetitions ?? currentSet.repetitions,
        weight: weight ?? currentSet.weight,
      );
    });
  }

  Future<void> _save() async {
    await _workoutService.addWorkoutLog(
      exerciseId: widget.exercise.id,
      exerciseName: widget.exercise.name,
      sets: _sets,
    );

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final totalVolume = _sets.fold<double>(
      0,
      (total, set) => total + (set.repetitions * set.weight),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exercise.name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Series realizadas',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),

          ...List.generate(_sets.length, (index) {
            final set = _sets[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Serie ${index + 1}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: _sets.length == 1
                              ? null
                              : () => _removeSet(index),
                          icon: const Icon(Icons.delete),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Repeticiones: ${set.repetitions}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Slider(
                      value: set.repetitions.toDouble(),
                      min: 1,
                      max: 50,
                      divisions: 49,
                      label: set.repetitions.toString(),
                      onChanged: (value) {
                        _updateSet(
                          index: index,
                          repetitions: value.round(),
                        );
                      },
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Peso: ${set.weight.toStringAsFixed(1)} kg',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Slider(
                      value: set.weight,
                      min: 0,
                      max: 250,
                      divisions: 500,
                      label: '${set.weight.toStringAsFixed(1)} kg',
                      onChanged: (value) {
                        _updateSet(
                          index: index,
                          weight: value,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),

          OutlinedButton.icon(
            onPressed: _addSet,
            icon: const Icon(Icons.add),
            label: const Text('Añadir serie'),
          ),

          const SizedBox(height: 20),

          Card(
            child: ListTile(
              leading: const Icon(Icons.calculate),
              title: const Text('Volumen total'),
              subtitle: Text('${totalVolume.toStringAsFixed(1)} kg'),
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _save,
            child: const Text('Guardar entrenamiento'),
          ),
        ],
      ),
    );
  }
}