import 'package:evos/core/app_theme.dart';
import 'package:evos/models/exercise.dart';
import 'package:evos/services/exercise_service.dart';
import 'package:evos/services/routine_service.dart';
import 'package:evos/widgets/simple_input.dart';
import 'package:flutter/material.dart';

class CreateRoutineScreen extends StatefulWidget {
  const CreateRoutineScreen({super.key});

  @override
  State<CreateRoutineScreen> createState() => _CreateRoutineScreenState();
}

class _CreateRoutineScreenState extends State<CreateRoutineScreen> {
  final TextEditingController _nameController = TextEditingController();

  final ExerciseService _exerciseService = ExerciseService();
  final RoutineService _routineService = RoutineService();

  final List<String> _selectedExerciseIds = [];
  final List<int> _selectedWeekdays = [];

  final List<_WeekDayItem> _weekDays = const [
    _WeekDayItem(1, 'Lun', 'Lunes'),
    _WeekDayItem(2, 'Mar', 'Martes'),
    _WeekDayItem(3, 'Mié', 'Miércoles'),
    _WeekDayItem(4, 'Jue', 'Jueves'),
    _WeekDayItem(5, 'Vie', 'Viernes'),
    _WeekDayItem(6, 'Sáb', 'Sábado'),
    _WeekDayItem(7, 'Dom', 'Domingo'),
  ];

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      _showMessage('Introduce un nombre para la rutina.');
      return;
    }

    if (_selectedWeekdays.isEmpty) {
      _showMessage('Selecciona al menos un día de entrenamiento.');
      return;
    }

    if (_selectedExerciseIds.isEmpty) {
      _showMessage('Selecciona al menos un ejercicio.');
      return;
    }

    await _routineService.addRoutine(
      name: _nameController.text.trim(),
      exerciseIds: _selectedExerciseIds,
      weekdays: _selectedWeekdays..sort(),
    );

    if (!mounted) return;
    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _toggleWeekday(int weekday) {
    setState(() {
      if (_selectedWeekdays.contains(weekday)) {
        _selectedWeekdays.remove(weekday);
      } else {
        _selectedWeekdays.add(weekday);
      }
    });
  }

  void _toggleExercise(String exerciseId) {
    setState(() {
      if (_selectedExerciseIds.contains(exerciseId)) {
        _selectedExerciseIds.remove(exerciseId);
      } else {
        _selectedExerciseIds.add(exerciseId);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _selectedDaysText {
    if (_selectedWeekdays.isEmpty) return 'Ningún día seleccionado';

    final orderedDays = [..._selectedWeekdays]..sort();

    return orderedDays
        .map((day) => _weekDays.firstWhere((item) => item.value == day).shortName)
        .join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear rutina'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Nueva rutina',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Configura cuándo entrenas y qué ejercicios tendrá esta rutina.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 24),

          SimpleInput(
            controller: _nameController,
            label: 'Nombre de la rutina',
          ),

          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.calendar_month),
                      SizedBox(width: 10),
                      Text(
                        'Días de entrenamiento',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    _selectedDaysText,
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: _weekDays.map((day) {
                      final selected = _selectedWeekdays.contains(day.value);

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: GestureDetector(
                            onTap: () => _toggleWeekday(day.value),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                              height: 82,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppTheme.primaryBlue
                                    : const Color(0xFF1B1B1B),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected
                                      ? AppTheme.primaryBlue
                                      : const Color(0xFF2A2A2A),
                                  width: 1.2,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    day.shortName,
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: selected
                                          ? Colors.white
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: selected
                                            ? Colors.white
                                            : Colors.white24,
                                      ),
                                    ),
                                    child: selected
                                        ? const Icon(
                                            Icons.check,
                                            size: 18,
                                            color: AppTheme.primaryBlue,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.fitness_center),
                      SizedBox(width: 10),
                      Text(
                        'Ejercicios',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${_selectedExerciseIds.length} seleccionados',
                    style: const TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 12),

                  StreamBuilder<List<Exercise>>(
                    stream: _exerciseService.getExercises(),
                    builder: (context, snapshot) {
                      final exercises = snapshot.data ?? [];

                      if (exercises.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Primero crea ejercicios desde la pantalla de entrenamiento.',
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      }

                      return Column(
                        children: exercises.map((exercise) {
                          final selected =
                              _selectedExerciseIds.contains(exercise.id);

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white.withOpacity(0.06)
                                  : const Color(0xFF141414),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected
                                    ? AppTheme.primaryBlue
                                    : const Color(0xFF2A2A2A),
                              ),
                            ),
                            child: ListTile(
                              onTap: () => _toggleExercise(exercise.id),
                              leading: Icon(
                                selected
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: selected
                                    ? AppTheme.primaryBlue
                                    : Colors.white54,
                              ),
                              title: Text(exercise.name),
                              subtitle: exercise.description.isNotEmpty
                                  ? Text(exercise.description)
                                  : const Text('Sin descripción'),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          ElevatedButton.icon(
            icon: const Icon(Icons.check),
            label: const Text('Guardar rutina'),
            onPressed: _save,
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _WeekDayItem {
  final int value;
  final String shortName;
  final String fullName;

  const _WeekDayItem(
    this.value,
    this.shortName,
    this.fullName,
  );
}