enum WorkoutType {
  running('Бег'),
  cycling('Велосипед'),
  swimming('Плавание'),
  gym('Тренажёрный зал'),
  other('Другое');

  const WorkoutType(this.title);
  final String title;
}

/// Неизменяемая запись. При редактировании меняются поля, но сохраняется id.
class Workout {
  const Workout({
    required this.id,
    required this.type,
    required this.date,
    required this.durationMinutes,
    this.distanceKm,
    this.note = '',
  });

  final String id;
  final WorkoutType type;
  final DateTime date;
  final int durationMinutes;
  final double? distanceKm;
  final String note;

  double? get paceMinPerKm {
    final distance = distanceKm;
    if (distance == null || distance <= 0) return null;
    return durationMinutes / distance;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'date': date.toIso8601String(),
    'durationMinutes': durationMinutes,
    'distanceKm': distanceKm,
    'note': note,
  };

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String,
      type: WorkoutType.values.byName(json['type'] as String),
      date: DateTime.parse(json['date'] as String),
      durationMinutes: json['durationMinutes'] as int,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      note: json['note'] as String,
    );
  }
}
