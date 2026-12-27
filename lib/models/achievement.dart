/// Условие награды и текущий результат из истории тренировок.
class Achievement {
  const Achievement(this.name, this.description, this.current, this.target);

  final String name;
  final String description;
  final num current;
  final int target;

  bool get earned => current >= target;
  double get progress => (current / target).clamp(0.0, 1.0);
}
