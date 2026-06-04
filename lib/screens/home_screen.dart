import 'package:evos/models/routine.dart';
import 'package:evos/models/routine_completion.dart';
import 'package:evos/screens/complete_routine_screen.dart';
import 'package:evos/screens/full_calendar_screen.dart';
import 'package:evos/services/routine_completion_service.dart';
import 'package:evos/services/routine_service.dart';
import 'package:flutter/material.dart';
import 'package:evos/core/app_theme.dart';
import 'package:evos/screens/complete_routine_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _dayName(int weekday) {
    const names = {
      1: 'Lun',
      2: 'Mar',
      3: 'Mié',
      4: 'Jue',
      5: 'Vie',
      6: 'Sáb',
      7: 'Dom',
    };

    return names[weekday] ?? '';
  }

  List<DateTime> _currentWeekDays() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));

    return List.generate(
      7,
      (index) => DateTime(monday.year, monday.month, monday.day + index),
    );
  }

  bool _hasScheduledTraining(List<Routine> routines, DateTime day) {
    return routines.any((routine) {
      return routine.weekdays.contains(day.weekday);
    });
  }

  bool _hasCompletedTraining(
    List<RoutineCompletion> completions,
    RoutineCompletionService service,
    DateTime day,
  ) {
    final key = service.dateKey(day);

    return completions.any((completion) {
      return completion.dateKey == key;
    });
  }

  int _calculateStreak({
    required List<Routine> routines,
    required List<RoutineCompletion> completions,
    required RoutineCompletionService completionService,
  }) {
    if (routines.isEmpty) return 0;

    int streak = 0;
    DateTime current = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final day = DateTime(current.year, current.month, current.day);

      final hasTraining = _hasScheduledTraining(routines, day);

      if (!hasTraining) {
        current = current.subtract(const Duration(days: 1));
        continue;
      }

      final completed = _hasCompletedTraining(
        completions,
        completionService,
        day,
      );

      if (completed) {
        streak++;
        current = current.subtract(const Duration(days: 1));
      } else {
        final today = DateTime.now();
        final isToday =
            day.year == today.year &&
            day.month == today.month &&
            day.day == today.day;

        if (isToday) {
          current = current.subtract(const Duration(days: 1));
          continue;
        }

        break;
      }
    }

    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final RoutineService routineService = RoutineService();
    final RoutineCompletionService completionService =
        RoutineCompletionService();

    final today = DateTime.now();
    final todayWeekday = today.weekday;
    final weekDays = _currentWeekDays();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 30),
            const SizedBox(width: 10),
            const Text('Home'),
          ],
        ),
      ),
      body: StreamBuilder<List<Routine>>(
        stream: routineService.getRoutines(),
        builder: (context, routineSnapshot) {
          final routines = routineSnapshot.data ?? [];

          return StreamBuilder<List<RoutineCompletion>>(
            stream: completionService.getAllCompletions(),
            builder: (context, completionSnapshot) {
              final completions = completionSnapshot.data ?? [];

              final todayCompletions = completions.where((completion) {
                return completion.dateKey == completionService.dateKey(today);
              }).toList();

              final completedRoutineIds = todayCompletions
                  .map((item) => item.routineId)
                  .toList();

              final todayRoutines = routines.where((routine) {
                return routine.weekdays.contains(todayWeekday);
              }).toList();

              final streak = _calculateStreak(
                routines: routines,
                completions: completions,
                completionService: completionService,
              );

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.local_fire_department,
                        color: Colors.orange,
                        size: 34,
                      ),
                      title: Text(
                        '$streak días de racha',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Días de entrenamiento cumplidos sin fallar',
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Calendario semanal',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.open_in_full),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FullCalendarScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 125,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: weekDays.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final day = weekDays[index];

                        final routinesForDay = routines.where((routine) {
                          final createdAt = DateTime(
                            routine.createdAt.year,
                            routine.createdAt.month,
                            routine.createdAt.day,
                          );

                          return routine.weekdays.contains(day.weekday) &&
                              !day.isBefore(createdAt);
                        }).length;

                        final completedForDay = completions.where((completion) {
                          return completion.dateKey ==
                              completionService.dateKey(day);
                        }).length;

                        final isToday =
                            day.day == today.day &&
                            day.month == today.month &&
                            day.year == today.year;

                        Color statusColor = const Color(0xFF555555);

                        if (routinesForDay > 0 &&
                            completedForDay >= routinesForDay) {
                          statusColor = Colors.green;
                        } else if (routinesForDay > 0) {
                          final hasOldRoutine = routines.any((routine) {
                            final createdAt = DateTime(
                              routine.createdAt.year,
                              routine.createdAt.month,
                              routine.createdAt.day,
                            );

                            return routine.weekdays.contains(day.weekday) &&
                                !day.isBefore(createdAt);
                          });

                          if (hasOldRoutine &&
                              day.isBefore(
                                DateTime(today.year, today.month, today.day),
                              )) {
                            statusColor = Colors.red;
                          } else {
                            statusColor = Colors.orange;
                          }
                        } else if (routinesForDay > 0) {
                          statusColor = Colors.orange;
                        }

                        return Container(
                          width: 82,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.18),
                            border: Border.all(
                              color: isToday
                                  ? AppTheme.primaryBlue
                                  : statusColor,
                              width: isToday ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _dayName(day.weekday),
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${day.day}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$completedForDay/$routinesForDay',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const Text(
                                'hechas',
                                style: TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Próximo entrenamiento',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  if (todayRoutines.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.event_available),
                        title: Text('Hoy no tienes entrenamientos'),
                        subtitle: Text(
                          'Puedes crear una rutina y asignarle días.',
                        ),
                      ),
                    )
                  else
                    ...todayRoutines.map((routine) {
                      final completed = completedRoutineIds.contains(
                        routine.id,
                      );

                      return Card(
                        child: ListTile(
                          leading: Icon(
                            completed
                                ? Icons.check_circle
                                : Icons.pending_actions,
                            color: completed ? Colors.green : Colors.orange,
                          ),
                          title: Text(routine.name),
                          subtitle: Text(
                            completed
                                ? 'Completada · toca para revisar'
                                : '${routine.exerciseIds.length} ejercicios pendientes',
                          ),
                          trailing: Icon(
                            completed ? Icons.edit : Icons.arrow_forward_ios,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CompleteRoutineScreen(routine: routine),
                              ),
                            );
                          },
                        ),
                      );
                    }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
