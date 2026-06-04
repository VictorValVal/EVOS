import 'package:evos/models/routine.dart';
import 'package:evos/models/routine_completion.dart';
import 'package:evos/services/routine_completion_service.dart';
import 'package:evos/services/routine_service.dart';
import 'package:flutter/material.dart';
import 'package:evos/core/app_theme.dart';
import 'package:evos/screens/complete_routine_screen.dart';

class FullCalendarScreen extends StatefulWidget {
  const FullCalendarScreen({super.key});

  @override
  State<FullCalendarScreen> createState() => _FullCalendarScreenState();
}

class _FullCalendarScreenState extends State<FullCalendarScreen> {
  final RoutineService _routineService = RoutineService();
  final RoutineCompletionService _completionService =
      RoutineCompletionService();

  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);

  List<Routine> _scheduledRoutinesForDay(List<Routine> routines, DateTime day) {
    return routines.where((routine) {
      final createdAt = DateTime(
        routine.createdAt.year,
        routine.createdAt.month,
        routine.createdAt.day,
      );

      return routine.weekdays.contains(day.weekday) && !day.isBefore(createdAt);
    }).toList();
  }

  void _previousMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    });
  }

  String _monthName(int month) {
    const months = {
      1: 'Enero',
      2: 'Febrero',
      3: 'Marzo',
      4: 'Abril',
      5: 'Mayo',
      6: 'Junio',
      7: 'Julio',
      8: 'Agosto',
      9: 'Septiembre',
      10: 'Octubre',
      11: 'Noviembre',
      12: 'Diciembre',
    };

    return months[month] ?? '';
  }

  List<DateTime?> _calendarDays() {
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final totalDays = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;

    final emptyStartDays = firstDay.weekday - 1;

    final days = <DateTime?>[];

    for (int i = 0; i < emptyStartDays; i++) {
      days.add(null);
    }

    for (int day = 1; day <= totalDays; day++) {
      days.add(DateTime(_visibleMonth.year, _visibleMonth.month, day));
    }

    while (days.length % 7 != 0) {
      days.add(null);
    }

    return days;
  }

  bool _sameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  int _scheduledCountForDay(List<Routine> routines, DateTime day) {
    return routines.where((routine) {
      final createdAt = DateTime(
        routine.createdAt.year,
        routine.createdAt.month,
        routine.createdAt.day,
      );

      return routine.weekdays.contains(day.weekday) && !day.isBefore(createdAt);
    }).length;
  }

  int _completedCountForDay(List<RoutineCompletion> completions, DateTime day) {
    final key = _completionService.dateKey(day);

    return completions.where((completion) {
      return completion.dateKey == key;
    }).length;
  }

  Color _statusColor({
    required DateTime day,
    required int scheduled,
    required int completed,
    required List<Routine> routines,
  }) {
    final today = DateTime.now();

    if (scheduled == 0) {
      return const Color(0xFF1A1A1A);
    }

    if (completed >= scheduled) {
      return Colors.green;
    }

    final hasOldRoutine = routines.any((routine) {
      final createdAt = DateTime(
        routine.createdAt.year,
        routine.createdAt.month,
        routine.createdAt.day,
      );

      return routine.weekdays.contains(day.weekday) && !day.isBefore(createdAt);
    });

    if (hasOldRoutine &&
        day.isBefore(DateTime(today.year, today.month, today.day))) {
      return Colors.red;
    }

    return Colors.orange;
  }

  String _statusText({
    required DateTime day,
    required int scheduled,
    required int completed,
  }) {
    final today = DateTime.now();

    if (scheduled == 0) return 'Descanso';
    if (completed >= scheduled) return 'Completado';

    if (day.isBefore(DateTime(today.year, today.month, today.day))) {
      return 'Fallado';
    }

    return 'Pendiente';
  }

  @override
  Widget build(BuildContext context) {
    final calendarDays = _calendarDays();

    return Scaffold(
      appBar: AppBar(title: const Text('Calendario de entrenamientos')),
      body: StreamBuilder<List<Routine>>(
        stream: _routineService.getRoutines(),
        builder: (context, routineSnapshot) {
          final routines = routineSnapshot.data ?? [];

          return StreamBuilder<List<RoutineCompletion>>(
            stream: _completionService.getAllCompletions(),
            builder: (context, completionSnapshot) {
              final completions = completionSnapshot.data ?? [];

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: _previousMonth,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          '${_monthName(_visibleMonth.month)} ${_visibleMonth.year}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _nextMonth,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('L'),
                      Text('M'),
                      Text('X'),
                      Text('J'),
                      Text('V'),
                      Text('S'),
                      Text('D'),
                    ],
                  ),

                  const SizedBox(height: 10),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: calendarDays.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      final day = calendarDays[index];

                      if (day == null) {
                        return const SizedBox.shrink();
                      }

                      final scheduled = _scheduledCountForDay(routines, day);
                      final completed = _completedCountForDay(completions, day);
                      final color = _statusColor(
                        day: day,
                        scheduled: scheduled,
                        completed: completed,
                        routines: routines,
                      );

                      final isToday = _sameDate(day, DateTime.now());

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          final status = _statusText(
                            day: day,
                            scheduled: scheduled,
                            completed: completed,
                          );

                          final routinesForDay = _scheduledRoutinesForDay(
                            routines,
                            day,
                          );

                          showModalBottomSheet(
                            context: context,
                            backgroundColor: const Color(0xFF111111),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            builder: (_) {
                              if (routinesForDay.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    'No hay rutinas programadas para el ${day.day}/${day.month}/${day.year}.',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                );
                              }

                              return Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${day.day}/${day.month}/${day.year}',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Estado: $status · $completed/$scheduled completadas',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.7),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ...routinesForDay.map((routine) {
                                      final isCompleted = completions.any((
                                        completion,
                                      ) {
                                        return completion.dateKey ==
                                                _completionService.dateKey(
                                                  day,
                                                ) &&
                                            completion.routineId == routine.id;
                                      });

                                      return Card(
                                        child: ListTile(
                                          leading: Icon(
                                            isCompleted
                                                ? Icons.check_circle
                                                : Icons.pending_actions,
                                            color: isCompleted
                                                ? Colors.green
                                                : Colors.orange,
                                          ),
                                          title: Text(routine.name),
                                          subtitle: Text(
                                            isCompleted
                                                ? 'Completada · toca para revisar'
                                                : '${routine.exerciseIds.length} ejercicios pendientes',
                                          ),
                                          trailing: Icon(
                                            isCompleted
                                                ? Icons.edit
                                                : Icons.arrow_forward_ios,
                                          ),
                                          onTap: () {
                                            Navigator.pop(context);

                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    CompleteRoutineScreen(
                                                      routine: routine,
                                                      selectedDate: day,
                                                    ),
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isToday ? AppTheme.primaryBlue : color,
                              width: isToday ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${day.day}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Icon(
                                scheduled == 0
                                    ? Icons.remove
                                    : completed >= scheduled
                                    ? Icons.check
                                    : day.isBefore(
                                        DateTime(
                                          DateTime.now().year,
                                          DateTime.now().month,
                                          DateTime.now().day,
                                        ),
                                      )
                                    ? Icons.close
                                    : Icons.schedule,
                                size: 16,
                                color: color,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Leyenda',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const _LegendItem(
                    color: Colors.green,
                    text: 'Entrenamiento completado',
                  ),
                  const _LegendItem(
                    color: Colors.orange,
                    text: 'Entrenamiento pendiente',
                  ),
                  const _LegendItem(
                    color: Colors.red,
                    text: 'Entrenamiento fallado',
                  ),
                  const _LegendItem(
                    color: Color(0xFF555555),
                    text: 'Día de descanso',
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: CircleAvatar(radius: 8, backgroundColor: color),
      title: Text(text),
    );
  }
}
