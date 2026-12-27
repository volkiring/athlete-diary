import 'package:athlete_diary/data/workout_store.dart';
import 'package:athlete_diary/models/workout.dart';
import 'package:athlete_diary/style.dart';
import 'package:flutter_test/flutter_test.dart';

import 'memory_preferences.dart';

Workout workout(
  String id,
  int day, {
  int minutes = 30,
  double? km,
  WorkoutType type = WorkoutType.running,
}) => Workout(
  id: id,
  type: type,
  date: DateTime(2026, 10, day),
  durationMinutes: minutes,
  distanceKm: km,
  note: 'Пробный забег',
);

void main() {
  late MemoryPreferences disk;
  late WorkoutStore store;
  final today = DateTime(2026, 10, 25, 18);

  test('суммарное время сохраняет полные часы и остаток минут', () {
    expect(durationText(0), '0 мин');
    expect(durationText(60), '1 ч');
    expect(durationText(125), '2 ч 5 мин');
  });

  setUp(() {
    disk = MemoryPreferences();
    store = WorkoutStore(disk);
  });

  test('график показывает семь дней, включая отдых и переход года', () async {
    final now = DateTime(2027, 1, 2, 16);
    final dates = [
      DateTime(2026, 12, 26), // раньше окна
      DateTime(2026, 12, 27),
      DateTime(2026, 12, 31, 8),
      DateTime(2026, 12, 31, 18),
      DateTime(2027, 1, 2),
      DateTime(2027, 1, 3), // позже окна
    ];
    for (final date in dates) {
      await store.save(
        Workout(
          id: date.toString(),
          date: date,
          type: WorkoutType.running,
          durationMinutes: 25,
        ),
      );
    }
    final week = store.activityLast7Days(now: now);
    expect(week.keys.first, DateTime(2026, 12, 27));
    expect(week.keys.last, DateTime(2027, 1, 2));
    expect(week.values, [25, 0, 0, 0, 50, 0, 25]);
  });

  test(
    'достижения зависят от числа тренировок и минут, прогресс ограничен',
    () async {
      expect(store.achievements.every((award) => award.progress == 0), isTrue);
      for (int i = 1; i <= 50; i++) {
        await store.save(workout('$i', 1, minutes: 20));
        final names = store.achievements
            .where((a) => a.earned)
            .map((a) => a.name);
        if (i == 1) expect(names, ['Первый шаг']);
        if (i == 10 || i == 49) expect(names, ['Первый шаг', 'Дисциплина']);
      }
      expect(store.achievements.where((a) => a.earned).map((a) => a.name), [
        'Первый шаг',
        'Дисциплина',
        'Чемпион',
        'Тысяча минут',
      ]);
      expect(store.achievements.first.progress, 1);
      await store.remove('1');
      expect(store.achievements.last.earned, isFalse);
    },
  );

  test(
    'для Марафонца учитываются только километры бега, включая правки',
    () async {
      await store.save(workout('ride', 1, km: 60, type: WorkoutType.cycling));
      await store.save(workout('first', 2, km: 21.123));
      await store.save(workout('second', 3, km: 20.876));
      final marathon = store.achievements.singleWhere(
        (a) => a.name == 'Марафонец',
      );
      expect(marathon.current, 41.999);
      expect(marathon.earned, isFalse);
      await store.save(workout('second', 3, km: 20.877));
      expect(
        store.achievements.singleWhere((a) => a.name == 'Марафонец').earned,
        isTrue,
      );
      await store.save(
        workout('second', 3, km: 20.877, type: WorkoutType.cycling),
      );
      expect(
        store.achievements.singleWhere((a) => a.name == 'Марафонец').earned,
        isFalse,
      );
    },
  );

  test(
    'дневник без настройки темы загружается и сохраняет старые данные',
    () async {
      disk.values['athlete_diary_v1'] = '{"weeklyGoal":4,"workouts":[{"id":"a","type":"running","date":"2026-10-25","durationMinutes":27,"distanceKm":5,"note":"Парк"}]}';
      await store.load();
      expect(store.darkMode, isFalse);
      disk.failWrites.value = true;
      await expectLater(store.toggleTheme(), throwsException);
      expect(store.darkMode, isFalse);
      disk.failWrites.value = false;
      await store.toggleTheme();
      await store.save(workout('new', 20));
      final restored = WorkoutStore(disk);
      await restored.load();
      expect(restored.darkMode, isTrue);
      expect(restored.weeklyGoal, 4);
      expect(restored.totalCount, 2);
      expect(restored.history().first.note, 'Парк');
    },
  );

  test(
    'для пустого дневника и занятий без дистанции нет выдуманных рекордов',
    () async {
      expect(store.records.longest, isNull);
      await store.save(workout('gym', 10, type: WorkoutType.gym));
      await store.save(workout('run', 11, minutes: 25));
      expect(store.records.longest?.id, 'gym');
      expect(store.records.farthest, isNull);
      expect(store.records.fastestRun, isNull);
    },
  );

  test('выбирает максимумы времени и километров, минимальный темп только среди пробежек', () async {
    await store.save(
      workout('ride', 1, minutes: 40, km: 20, type: WorkoutType.cycling),
    );
    await store.save(workout('gym', 2, minutes: 60, type: WorkoutType.gym));
    await store.save(workout('slow', 3, minutes: 30, km: 5));
    await store.save(workout('fast', 4, minutes: 27, km: 5));
    final restored = WorkoutStore(disk);
    await restored.load();
    expect(restored.records.longest?.id, 'gym');
    expect(restored.records.farthest?.id, 'ride');
    expect(restored.records.fastestRun?.id, 'fast');
  });

  test(
    'при равенстве остаётся первая запись, правка и удаление меняют лидера',
    () async {
      await store.save(workout('a', 1, km: 5));
      await store.save(workout('b', 2, km: 5));
      expect(store.records.fastestRun?.id, 'a');
      expect(store.records.longest?.id, 'a');
      expect(store.records.farthest?.id, 'a');
      await store.save(workout('a', 1, minutes: 15, km: 2));
      expect(store.records.longest?.id, 'b');
      expect(store.records.farthest?.id, 'b');
      expect(store.records.fastestRun?.id, 'b');
      await store.remove('b');
      expect(store.records.fastestRun?.id, 'a');
      await store.remove('a');
      expect(store.records.fastestRun, isNull);
      expect(store.records.farthest, isNull);
      expect(store.records.longest, isNull);
    },
  );

  test('суммирует минуты и километры, фильтрует только историю', () async {
    await store.save(workout('1', 1, km: 5));
    await store.save(workout('2', 2, minutes: 60, type: WorkoutType.gym));
    expect(store.history(type: WorkoutType.gym).single.id, '2');
    expect(store.history(type: WorkoutType.swimming), isEmpty);
    expect(store.totalCount, 2);
    expect(store.totalMinutes, 90);
    expect(store.totalDistanceKm, 5);
  });

  test('сначала новые, при одинаковой дате сначала последняя запись', () async {
    await store.save(workout('1', 10));
    await store.save(workout('2', 1));
    await store.save(workout('3', 10));
    expect(store.history().map((w) => w.id), ['3', '1', '2']);
  });

  test(
    'после перезапуска остаются цель и правки, удалённое не возвращается',
    () async {
      await store.save(workout('1', 1, km: 5));
      await store.save(workout('1', 4, minutes: 45, type: WorkoutType.gym));
      await store.save(workout('2', 1));
      await store.remove('2');
      await store.setWeeklyGoal(5);
      final restored = WorkoutStore(disk);
      await restored.load();
      final item = restored.history().single;
      expect(item.id, '1');
      expect(item.date, DateTime(2026, 10, 4));
      expect(item.type, WorkoutType.gym);
      expect(item.note, 'Пробный забег');
      expect(item.distanceKm, isNull);
      expect(restored.totalMinutes, 45);
      expect(restored.weeklyGoal, 5);
    },
  );

  test('считает с полуночи шесть дней назад, исключает будущее', () async {
    for (final day in [18, 19, 25, 26]) {
      await store.save(workout('$day', day));
    }
    expect(store.countLastDays(7, now: today), 2);
    expect(store.goalProgress(now: today), closeTo(2 / 3, 0.001));
    await store.setWeeklyGoal(1);
    expect(store.goalProgress(now: today), 1.0);
    expect(() => store.setWeeklyGoal(0), throwsRangeError);
    expect(() => store.setWeeklyGoal(8), throwsRangeError);
  });

  test('считает тренировки, даже если они в один день', () async {
    await store.save(workout('1', 25));
    await store.save(workout('2', 25));
    expect(store.countLastDays(7, now: today), 2);
  });

  test('темп переводится в минуты и секунды и учитывает округление', () {
    expect(workout('1', 1).paceMinPerKm, isNull);
    expect(workout('2', 1, km: 0).paceMinPerKm, isNull);
    final pace = workout('3', 1, minutes: 27, km: 5).paceMinPerKm!;
    expect(pace, 5.4);
    expect(paceText(pace), '5:24');
    expect(paceText(5.999), '6:00');
  });

  test(
    'ошибка записи не меняет статистику, сохранение можно повторить',
    () async {
      await store.save(workout('1', 1, km: 2.5));
      disk.failWrites.value = true;
      await expectLater(store.remove('1'), throwsException);
      expect(store.totalDistanceKm, 2.5);
      disk.failWrites.value = false;
      await store.remove('1');
      expect(store.totalCount, 0);
    },
  );
}
