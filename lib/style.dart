import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'models/workout.dart';

const blue = Color(0xFF2454D8);
const ink = Color(0xFF11284C);
const muted = Color(0xFF566984);
const paper = Color(0xFFF4F7FC);
const line = Color(0xFFE0E7F2);
const heading = TextStyle(
  fontSize: 21,
  fontWeight: FontWeight.w800,
  letterSpacing: -0.6,
);
const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);

final diaryTheme = ThemeData(
  fontFamily: 'Manrope',
  colorScheme: ColorScheme.fromSeed(seedColor: blue)
      .copyWith(primary: blue, onSurface: ink, surface: Colors.white),
  scaffoldBackgroundColor: paper,
  appBarTheme: const AppBarTheme(
    backgroundColor: paper,
    foregroundColor: ink,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontFamily: 'Manrope',
      color: ink,
      fontSize: 20,
      fontWeight: FontWeight.w800,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w800,
        fontSize: 16,
      ),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    hintStyle: const TextStyle(color: muted, fontSize: 15),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: line),
    ),
    errorMaxLines: 3,
  ),
  dividerColor: line,
  snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
);

class SportIcon extends StatelessWidget {
  const SportIcon(this.type, {super.key, this.size = 46});
  final WorkoutType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (type) {
      WorkoutType.running => (Icons.directions_run_rounded, blue),
      WorkoutType.cycling => (
        Icons.directions_bike_rounded,
        const Color(0xFF00836D),
      ),
      WorkoutType.swimming => (Icons.pool_rounded, const Color(0xFF007DAC)),
      WorkoutType.gym => (
        Icons.fitness_center_rounded,
        const Color(0xFFBF510E),
      ),
      WorkoutType.other => (Icons.sports_rounded, const Color(0xFF7044BC)),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(size * 0.33),
      ),
      child: Icon(icon, size: size * 0.57, color: color),
    );
  }
}

String distanceText(double km) => NumberFormat('0.###', 'ru').format(km);

String durationText(int minutes) {
  if (minutes < 60) return '$minutes мин';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours ч' : '$hours ч $rest мин';
}

// Округление до разделения на минуты и секунды исключает записи вида 5:60.
String paceText(double minutes) {
  final seconds = (minutes * 60).round();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

void showSaveError(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Не удалось сохранить. Повторите попытку.')),
  );
}
