import 'package:evos/models/exercise.dart';
import 'package:evos/models/routine.dart';
import 'package:evos/screens/create_exercise_screen.dart';
import 'package:evos/screens/create_routine_screen.dart';
import 'package:evos/screens/edit_routine_screen.dart';
import 'package:evos/services/exercise_service.dart';
import 'package:evos/services/routine_service.dart';
import 'package:flutter/material.dart';

class WorkoutScreen extends StatelessWidget {
  WorkoutScreen({super.key});

  final ExerciseService exerciseService = ExerciseService();
  final RoutineService routineService = RoutineService();

  Future<void> _showEditExerciseDialog(
    BuildContext context,
    Exercise exercise,
  ) async {
    final nameController = TextEditingController(text: exercise.name);
    final descriptionController = TextEditingController(
      text: exercise.description,
    );

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Editar ejercicio'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      final name = nameController.text.trim();

                      if (name.isEmpty) return;

                      await exerciseService.updateExercise(
                        id: exercise.id,
                        name: name,
                        description: descriptionController.text.trim(),
                      );

                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
  }

  Future<void> _confirmDeleteExercise(
    BuildContext context,
    Exercise exercise,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Eliminar ejercicio'),
          content: Text('¿Eliminar "${exercise.name}"?'),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Eliminar'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await exerciseService.deleteExercise(exercise.id);
    }
  }

  Future<void> _confirmDeleteRoutine(
    BuildContext context,
    Routine routine,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Eliminar rutina'),
          content: Text('¿Eliminar "${routine.name}"?'),
          actions: [
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Eliminar'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await routineService.deleteRoutine(routine.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Entrenamiento')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.playlist_add),
            label: const Text('Crear rutina'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateRoutineScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.fitness_center),
            label: const Text('Crear ejercicio'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateExerciseScreen()),
              );
            },
          ),
          const SizedBox(height: 24),

          StreamBuilder<List<Routine>>(
            stream: routineService.getRoutines(),
            builder: (context, snapshot) {
              final routines = snapshot.data ?? [];

              return Card(
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  initiallyExpanded: true,
                  leading: const Icon(Icons.assignment),
                  title: const Text(
                    'Tus rutinas',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${routines.length} rutinas creadas'),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  children: [
                    if (routines.isEmpty)
                      const ListTile(
                        title: Text('No tienes rutinas'),
                        subtitle: Text('Crea una rutina y asígnale días.'),
                      )
                    else
                      ...routines.map((routine) {
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.assignment),
                            title: Text(routine.name),
                            subtitle: Text(
                              '${routine.exerciseIds.length} ejercicios · ${routine.weekdays.length} días',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EditRoutineScreen(routine: routine),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () {
                                    _confirmDeleteRoutine(context, routine);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          StreamBuilder<List<Exercise>>(
            stream: exerciseService.getExercises(),
            builder: (context, snapshot) {
              final exercises = snapshot.data ?? [];

              return Card(
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  initiallyExpanded: false,
                  leading: const Icon(Icons.fitness_center),
                  title: const Text(
                    'Tus ejercicios',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${exercises.length} ejercicios creados'),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  children: [
                    if (exercises.isEmpty)
                      const ListTile(
                        title: Text('No tienes ejercicios creados'),
                        subtitle: Text(
                          'Crea ejercicios para añadirlos a rutinas.',
                        ),
                      )
                    else
                      ...exercises.map((exercise) {
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.fitness_center),
                            title: Text(exercise.name),
                            subtitle: exercise.description.isNotEmpty
                                ? Text(exercise.description)
                                : const Text('Sin descripción'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () {
                                    _showEditExerciseDialog(context, exercise);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () {
                                    _confirmDeleteExercise(context, exercise);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
