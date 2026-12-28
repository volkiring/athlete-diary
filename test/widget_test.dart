import 'package:athlete_diary/data/workout_store.dart';
import 'package:athlete_diary/main.dart';
import 'package:athlete_diary/models/workout.dart';
import 'package:athlete_diary/screens/activity_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'memory_preferences.dart';

void main() {
  late MemoryPreferences disk;
  late WorkoutStore store;

  setUp(() {
    disk = MemoryPreferences();
    store = WorkoutStore(disk);
  });

  Future<void> start(WidgetTester tester, {double width = 390}) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AthleteDiaryApp(store: store));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('график, медали и переключение темы на экране 320 пикселей', (
    tester,
  ) async {
    await start(tester, width: 320);
    final chart = find.byType(ActivityChart);
    expect(
      find.descendant(of: chart, matching: find.byType(Tooltip)),
      findsNWidgets(7),
    );
    expect(find.text('0 из 5'), findsOneWidget);
    await tap(tester, find.byTooltip('Тёмная тема'));
    expect(Theme.of(tester.element(chart)).brightness, Brightness.dark);
    await store.save(
      Workout(
        id: '1',
        type: WorkoutType.running,
        date: DateTime.now(),
        durationMinutes: 30,
        distanceKm: 5,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: chart, matching: find.text('30')),
      findsOneWidget,
    );
    expect(find.text('1 из 5'), findsOneWidget);
    await tap(tester, find.text('Достижения'));
    expect(find.text('Получено'), findsOneWidget);
    expect(find.text('5 / 42'), findsOneWidget);
    expect(find.text('Дисциплина'), findsOneWidget);
    await tap(tester, find.byTooltip('Закрыть'));
    await tap(tester, find.byTooltip('Светлая тема'));
    expect(Theme.of(tester.element(chart)).brightness, Brightness.light);
  });

  testWidgets('на телефоне рекорд открывает форму и меняется после правки', (
    tester,
  ) async {
    await start(tester, width: 320);
    await tap(tester, find.text('Личные рекорды'));
    expect(find.text('Запишите пробежку с дистанцией'), findsOneWidget);
    await store.save(
      Workout(
        id: 'run',
        date: DateTime(2026, 1, 1),
        type: WorkoutType.running,
        durationMinutes: 27,
        distanceKm: 5,
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Темп бега'));
    expect(find.text('Изменить тренировку'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('duration')), '30');
    await tap(tester, find.text('Сохранить изменения'));
    expect(store.totalCount, 1);
    expect(
      find.descendant(
        of: find.byType(ExpansionTile),
        matching: find.text('6:00 мин/км'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'на широком экране фильтр истории не скрывает рекорд другого вида',
    (tester) async {
      await store.save(
        Workout(
          id: 'ride',
          date: DateTime(2026, 1, 1),
          type: WorkoutType.cycling,
          durationMinutes: 45,
          distanceKm: 15,
        ),
      );
      await start(tester, width: 1024);
      await tap(tester, find.text('Все виды'));
      await tap(tester, find.text('Бег'));
      expect(find.text('Таких тренировок пока нет'), findsOneWidget);
      expect(find.text('15 км'), findsNWidgets(2));
      expect(find.text('Запишите пробежку с дистанцией'), findsOneWidget);
    },
  );

  testWidgets('календарь на русском, фильтр можно снять через меню', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Добавить тренировку'));
    await tap(tester, find.byKey(const Key('date')));
    expect(find.text('Выберите дату'), findsOneWidget);
    await tap(tester, find.text('Отмена'));
    await tester.enterText(find.byKey(const Key('duration')), '60');
    await tap(tester, find.text('Сохранить'));
    expect(find.text('1 ч'), findsOneWidget);
    await tap(tester, find.text('Все виды'));
    await tap(tester, find.text('Плавание'));
    expect(find.text('Таких тренировок пока нет'), findsOneWidget);
    await tap(tester, find.text('Плавание'));
    await tap(tester, find.text('Все виды'));
    expect(
      find.descendant(
        of: find.byType(Dismissible),
        matching: find.text('60 мин'),
      ),
      findsOneWidget,
    );
  });
  testWidgets(
    'добавление, валидация, правка, отмена и подтверждение удаления',
    (tester) async {
      await start(tester);
      expect(find.text('Пока нет тренировок'), findsOneWidget);
      await tap(tester, find.text('Добавить тренировку'));
      final duration = find.byKey(const Key('duration'));
      final distance = find.byKey(const Key('distance'));
      await tester.enterText(duration, '0');
      await tester.enterText(distance, 'NaN');
      await tap(tester, find.text('Сохранить'));
      expect(find.textContaining('целое число'), findsOneWidget);
      expect(find.textContaining('Укажите километры'), findsOneWidget);
      expect(store.totalCount, 0);
      await tester.enterText(duration, '27');
      await tester.enterText(distance, '5,0');
      await tester.enterText(find.byKey(const Key('note')), 'В парке');
      await tap(tester, find.text('Сохранить'));
      await tester.drag(find.byType(ListView), const Offset(0, -240));
      await tester.pumpAndSettle();
      expect(find.text('5:24 мин/км'), findsOneWidget);
      expect(find.text('В парке'), findsOneWidget);
      final id = store.history().single.id;

      await tap(tester, find.text('В парке'));
      await tester.enterText(duration, '40');
      await tester.enterText(distance, '');
      await tap(tester, find.text('Сохранить изменения'));
      expect(store.history().single.id, id);
      expect(store.totalMinutes, 40);
      expect(store.totalDistanceKm, 0);
      expect(find.text('5:24 мин/км'), findsNothing);

      await tap(tester, find.byTooltip('Действия'));
      await tap(tester, find.text('Удалить'));
      await tap(tester, find.text('Отмена'));
      expect(store.totalCount, 1);
      await tester.drag(find.byType(Dismissible), const Offset(-350, 0));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Удалить'));
      expect(store.totalCount, 0);
    },
  );

  testWidgets(
    'изменение цели, выбор спорта, фильтрация и сброс на узком экране',
    (tester) async {
      await start(tester, width: 320);
      await tap(tester, find.text('Цель на неделю'));
      await tap(tester, find.byTooltip('Увеличить'));
      await tap(tester, find.text('Сохранить'));
      expect(store.weeklyGoal, 4);
      await tap(tester, find.text('Добавить тренировку'));
      await tap(tester, find.byKey(const Key('type')));
      await tap(tester, find.text('Тренажёрный зал').last);
      await tester.enterText(find.byKey(const Key('duration')), '60');
      await tap(tester, find.text('Сохранить'));
      expect(store.history().single.type, WorkoutType.gym);
      await tester.drag(find.byType(ListView), const Offset(0, -240));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Все виды').hitTestable());
      await tap(tester, find.text('Бег').last);
      expect(find.text('Таких тренировок пока нет'), findsOneWidget);
      await tap(tester, find.text('Показать все'));
      expect(
        find.descendant(
          of: find.byType(Dismissible),
          matching: find.text('60 мин'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('при ошибке записи форма сохраняет введённые данные', (
    tester,
  ) async {
    await start(tester, width: 1120);
    await tap(tester, find.text('Добавить тренировку'));
    await tester.enterText(find.byKey(const Key('duration')), '45');
    disk.failWrites.value = true;
    await tap(tester, find.text('Сохранить'));
    expect(find.textContaining('Не удалось сохранить'), findsOneWidget);
    expect(store.totalCount, 0);
    disk.failWrites.value = false;
    await tap(tester, find.text('Сохранить'));
    expect(store.totalMinutes, 45);
  });

  testWidgets('нечитаемый дневник не перезаписывается', (tester) async {
    await store.setWeeklyGoal(4);
    final key = disk.values.keys.single;
    disk.values[key] = '{broken';
    await start(tester);
    expect(find.text('Не удалось открыть дневник'), findsOneWidget);
    expect(disk.values[key], '{broken');
    expect(find.text('Добавить тренировку'), findsNothing);
    disk.values.clear();
    await tap(tester, find.text('Попробовать снова'));
    expect(find.text('Добавить тренировку'), findsOneWidget);
  });
}
