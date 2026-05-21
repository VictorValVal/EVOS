class Routine {
  final String id;
  final String name;
  final List<String> exerciseIds;
  final List<int> weekdays;
  final DateTime createdAt;

  Routine({
    required this.id,
    required this.name,
    required this.exerciseIds,
    required this.weekdays,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'exerciseIds': exerciseIds,
      'weekdays': weekdays,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Routine.fromMap(String id, Map<String, dynamic> map) {
    return Routine(
      id: id,
      name: map['name'] ?? '',
      exerciseIds: List<String>.from(map['exerciseIds'] ?? []),
      weekdays: List<int>.from(map['weekdays'] ?? []),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}