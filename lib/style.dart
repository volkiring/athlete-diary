import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'models/workout.dart';

const heading = TextStyle(
  fontSize: 21,
  fontWeight: FontWeight.w800,
  letterSpacing: -0.6,
);
const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);

final lightTheme = diaryTheme(Brightness.light);
final darkTheme = diaryTheme(Brightness.dark);

ThemeData diaryTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final paper = dark ? const Color(0xFF101A2D) : const Color(0xFFF4F7FC);
  final ink = dark ? const Color(0xFFF2F6FF) : const Color(0xFF11284C);
  final muted = dark ? const Color(0xFFB2C2DF) : const Color(0xFF566984);
  final line = dark ? const Color(0xFF344866) : const Color(0xFFE0E7F2);
  final surface = dark ? const Color(0xFF1A2943) : Colors.white;
  const blue = Color(0xFF2454D8);
  return ThemeData(
    fontFamily: 'Manrope',
    colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: brightness)
        .copyWith(
          primary: dark ? const Color(0xFFA3C1FF) : blue,
          onSurface: ink,
          surface: surface,
          onSurfaceVariant: muted,
          outlineVariant: line,
        ),
    scaffoldBackgroundColor: paper,
    appBarTheme: AppBarTheme(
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
      fillColor: surface,
      hintStyle: TextStyle(color: muted, fontSize: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: line),
      ),
      errorMaxLines: 3,
    ),
    dividerColor: line,
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

Color studioColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF5775A5)
    : const Color(0xFFDEEBFF);

class SportIcon extends StatelessWidget {
  const SportIcon(this.type, {super.key, this.size = 46});
  final WorkoutType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, base) = switch (type) {
      WorkoutType.running => (
        Icons.directions_run_rounded,
        const Color(0xFF2454D8),
      ),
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
    final color = Theme.of(context).brightness == Brightness.dark
        ? Color.lerp(base, Colors.white, 0.52)!
        : base;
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
