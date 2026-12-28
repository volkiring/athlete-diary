import 'package:athlete_diary/data/workout_store.dart';
import 'package:athlete_diary/main.dart';
import 'package:athlete_diary/models/exercise.dart';
import 'package:athlete_diary/screens/exercise_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'memory_preferences.dart';

void main() {
  Future<void> openLibrary(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = WorkoutStore(MemoryPreferences());
    await tester.pumpWidget(AthleteDiaryApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Техника упражнений'));
    await tester.pumpAndSettle();
  }

  Future<void> openExercise(WidgetTester tester, Exercise exercise) async {
    final title = find.text(exercise.title);
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
    expect(find.byType(ExercisePlayer), findsOneWidget);
    expect(find.text(exercise.steps.first), findsOneWidget);
    expect(find.text(exercise.mistake), findsOneWidget);
  }

  testWidgets('все шесть упражнений доступны на экране 320 пикселей', (
    tester,
  ) async {
    await openLibrary(tester, 320);
    expect(exercises.length, 6);
    for (final exercise in exercises) {
      await openExercise(tester, exercise);
      expect(find.image(AssetImage(exercise.animation)), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Добавить тренировку'), findsOneWidget);
  });

  testWidgets('пауза, замедление и перемотка меняют ход повтора', (
    tester,
  ) async {
    await openLibrary(tester, 1100);
    final exercise = exercises.first;
    await openExercise(tester, exercise);
    double time() => tester.widget<Slider>(find.byType(Slider)).value;
    final start = time();
    await tester.pump(const Duration(milliseconds: 400));
    expect(time() - start, closeTo(0.1, 0.005));
    await tester.tap(find.byTooltip('Пауза'));
    await tester.pumpAndSettle();
    final paused = time();
    await tester.pump(const Duration(seconds: 1));
    expect(time(), paused);
    await tester.tap(find.text('1×'));
    await tester.pumpAndSettle();
    expect(find.text('0,5×'), findsOneWidget);
    expect(time(), paused);
    await tester.tap(find.byTooltip('Воспроизвести'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(time() - paused, closeTo(0.05, 0.005));
    final slider = tester.getRect(find.byType(Slider));
    await tester.tapAt(slider.center + Offset(slider.width * .2, 0));
    await tester.pumpAndSettle();
    expect(find.text(exercise.phases.last), findsOneWidget);
    expect(find.byTooltip('Воспроизвести'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  });
}
