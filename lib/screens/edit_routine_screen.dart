import 'package:evos/models/exercise.dart';
import 'package:evos/models/routine.dart';
import 'package:evos/services/exercise_service.dart';
import 'package:evos/services/routine_service.dart';
import 'package:evos/widgets/simple_input.dart';
import 'package:flutter/material.dart';

class EditRoutineScreen extends StatefulWidget {
  final Routine routine;

  const EditRoutineScreen({
    super.key,
    required this.routine,
  });

  @override
  State<EditRoutineScreen> createState() =>
      _EditRoutineScreenState();
}

class _EditRoutineScreenState
    extends State<EditRoutineScreen> {
  final TextEditingController _nameController =
      TextEditingController();

  final ExerciseService _exerciseService =
      ExerciseService();

  final RoutineService _routineService =
      RoutineService();

  late List<String> _selectedExerciseIds;
  late List<int> _selectedWeekdays;

  final Map<int, String> _days = {
    1: 'Lunes',
    2: 'Martes',
    3: 'Miércoles',
    4: 'Jueves',
    5: 'Viernes',
    6: 'Sábado',
    7: 'Domingo',
  };

  @override
  void initState() {
    super.initState();

    _nameController.text = widget.routine.name;

    _selectedExerciseIds =
        List.from(widget.routine.exerciseIds);

    _selectedWeekdays =
        List.from(widget.routine.weekdays);
  }

  Future<void> _save() async {
    await _routineService.updateRoutine(
      id: widget.routine.id,
      name: _nameController.text.trim(),
      exerciseIds: _selectedExerciseIds,
      weekdays: _selectedWeekdays,
    );

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar rutina'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SimpleInput(
            controller: _nameController,
            label: 'Nombre de rutina',
          ),

          const SizedBox(height: 24),

          const Text(
            'Días',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          ..._days.entries.map((day) {
            return CheckboxListTile(
              value:
                  _selectedWeekdays.contains(day.key),
              title: Text(day.value),
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selectedWeekdays.add(day.key);
                  } else {
                    _selectedWeekdays.remove(day.key);
                  }
                });
              },
            );
          }),

          const SizedBox(height: 24),

          const Text(
            'Ejercicios',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          StreamBuilder<List<Exercise>>(
            stream: _exerciseService.getExercises(),
            builder: (context, snapshot) {
              final exercises = snapshot.data ?? [];

              return Column(
                children: exercises.map((exercise) {
                  return CheckboxListTile(
                    value: _selectedExerciseIds
                        .contains(exercise.id),
                    title: Text(exercise.name),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedExerciseIds
                              .add(exercise.id);
                        } else {
                          _selectedExerciseIds
                              .remove(exercise.id);
                        }
                      });
                    },
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _save,
            child: const Text('Guardar cambios'),
          ),
        ],
      ),
    );
  }
}