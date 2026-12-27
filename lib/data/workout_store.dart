import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout.dart';

/// Единственный источник данных для обоих экранов.
class WorkoutStore extends ChangeNotifier {
  WorkoutStore(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _key = 'athlete_diary_v1';
  List<Workout> _workouts = [];
  int _weeklyGoal = 3;
  bool _saving = false;

  Future<void> load() async {
    final text = await _preferences.getString(_key);
    if (text == null) return;

    final data = jsonDecode(text) as Map<String, dynamic>;
    final goal = data['weeklyGoal'] as int;
    RangeError.checkValueInInterval(goal, 1, 7);
    final items = data['workouts'] as List;
    _workouts = [
      for (final item in items) Workout.fromJson(item as Map<String, dynamic>),
    ];
    _weeklyGoal = goal;
    notifyListeners();
  }

  /// Сначала сохраняем весь небольшой дневник одной строкой. При ошибке
  /// экран и статистика продолжают показывать последнюю успешную версию.
  Future<void> _commit(List<Workout> workouts, int goal) async {
    if (_saving) throw StateError('Уже идёт сохранение');
    _saving = true;
    try {
      final text = jsonEncode({
        'weeklyGoal': goal,
        'workouts': [for (final workout in workouts) workout.toJson()],
      });
      await _preferences.setString(_key, text);
      _workouts = workouts;
      _weeklyGoal = goal;
      notifyListeners();
    } finally {
      _saving = false;
    }
  }

  Future<void> save(Workout workout) {
    final updated = [..._workouts];
    final index = updated.indexWhere((item) => item.id == workout.id);
    if (index == -1) {
      updated.add(workout);
    } else {
      updated[index] = workout;
    }
    return _commit(updated, _weeklyGoal);
  }

  Future<void> remove(String id) {
    final remaining = _workouts.where((w) => w.id != id).toList();
    return _commit(remaining, _weeklyGoal);
  }

  Future<void> setWeeklyGoal(int goal) {
    RangeError.checkValueInInterval(goal, 1, 7);
    return _commit(_workouts, goal);
  }

  /// В один день первой показываем запись, добавленную последней.
  List<Workout> history({WorkoutType? type}) {
    final result = _workouts
        .where((w) => type == null || w.type == type)
        .toList();
    result.sort((a, b) {
      final order = b.date.compareTo(a.date);
      return order != 0 ? order : b.id.compareTo(a.id);
    });
    return result;
  }

  int get totalCount => _workouts.length;
  int get totalMinutes =>
      _workouts.fold(0, (sum, w) => sum + w.durationMinutes);
  double get totalDistanceKm =>
      _workouts.fold(0.0, (sum, w) => sum + (w.distanceKm ?? 0));
  int get weeklyGoal => _weeklyGoal;

  /// За один проход находим три тренировки. При равенстве остаётся
  /// первая добавленная запись. Фильтр истории на рекорды не влияет.
  ({Workout? longest, Workout? farthest, Workout? fastestRun}) get records {
    Workout? longest;
    Workout? farthest;
    Workout? fastestRun;

    for (final item in _workouts) {
      if (item.durationMinutes > (longest?.durationMinutes ?? 0)) {
        longest = item;
      }
      if ((item.distanceKm ?? 0) > (farthest?.distanceKm ?? 0)) {
        farthest = item;
      }

      // Чем меньше минут на километр, тем быстрее пробежка.
      final pace = item.paceMinPerKm;
      if (item.type == WorkoutType.running &&
          pace != null &&
          pace < (fastestRun?.paceMinPerKm ?? double.infinity)) {
        fastestRun = item;
      }
    }
    return (longest: longest, farthest: farthest, fastestRun: fastestRun);
  }

  /// Семь календарных дней, включая сегодня. Верхняя граница не входит.
  int countLastDays(int days, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final from = DateTime(today.year, today.month, today.day - days + 1);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    return _workouts
        .where((w) => !w.date.isBefore(from) && w.date.isBefore(tomorrow))
        .length;
  }

  double goalProgress({DateTime? now}) =>
      (countLastDays(7, now: now) / _weeklyGoal).clamp(0.0, 1.0);
}
