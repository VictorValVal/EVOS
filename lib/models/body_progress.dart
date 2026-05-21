class BodyProgress {
  final String id;
  final double weight;
  final String? photoUrl;
  final DateTime date;

  BodyProgress({
    required this.id,
    required this.weight,
    this.photoUrl,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'weight': weight,
      'photoUrl': photoUrl,
      'date': date.toIso8601String(),
    };
  }

  factory BodyProgress.fromMap(String id, Map<String, dynamic> map) {
    return BodyProgress(
      id: id,
      weight: (map['weight'] ?? 0).toDouble(),
      photoUrl: map['photoUrl'],
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
    );
  }
}