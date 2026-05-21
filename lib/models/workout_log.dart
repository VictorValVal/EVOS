class WorkoutSet {
  final int repetitions;
  final double weight;

  WorkoutSet({
    required this.repetitions,
    required this.weight,
  });

  Map<String, dynamic> toMap() {
    return {
      'repetitions': repetitions,
      'weight': weight,
    };
  }

  factory WorkoutSet.fromMap(Map<String, dynamic> map) {
    return WorkoutSet(
      repetitions: map['repetitions'] ?? 0,
      weight: (map['weight'] ?? 0).toDouble(),
    );
  }
}

class WorkoutLog {
  final String id;
  final String exerciseId;
  final String exerciseName;
  final List<WorkoutSet> sets;
  final DateTime date;

  WorkoutLog({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
    required this.date,
  });

  int get totalRepetitions {
    return sets.fold(0, (total, set) => total + set.repetitions);
  }

  double get maxWeight {
    if (sets.isEmpty) return 0;
    return sets
        .map((set) => set.weight)
        .reduce((a, b) => a > b ? a : b);
  }

  double get totalVolume {
    return sets.fold(
      0,
      (total, set) => total + (set.repetitions * set.weight),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'sets': sets.map((set) => set.toMap()).toList(),
      'date': date.toIso8601String(),
    };
  }

  factory WorkoutLog.fromMap(String id, Map<String, dynamic> map) {
    return WorkoutLog(
      id: id,
      exerciseId: map['exerciseId'] ?? '',
      exerciseName: map['exerciseName'] ?? '',
      sets: List<Map<String, dynamic>>.from(map['sets'] ?? [])
          .map((set) => WorkoutSet.fromMap(set))
          .toList(),
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
    );
  }
}