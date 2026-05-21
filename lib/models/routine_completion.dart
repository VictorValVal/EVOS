class RoutineCompletion {
  final String id;
  final String routineId;
  final String routineName;
  final String dateKey;
  final DateTime completedAt;

  RoutineCompletion({
    required this.id,
    required this.routineId,
    required this.routineName,
    required this.dateKey,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'routineId': routineId,
      'routineName': routineName,
      'dateKey': dateKey,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory RoutineCompletion.fromMap(String id, Map<String, dynamic> map) {
    return RoutineCompletion(
      id: id,
      routineId: map['routineId'] ?? '',
      routineName: map['routineName'] ?? '',
      dateKey: map['dateKey'] ?? '',
      completedAt:
          DateTime.tryParse(map['completedAt'] ?? '') ?? DateTime.now(),
    );
  }
}