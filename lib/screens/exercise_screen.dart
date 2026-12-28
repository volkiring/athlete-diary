import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../style.dart';
import 'exercise_player.dart';

class ExerciseScreen extends StatelessWidget {
  const ExerciseScreen({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final player = ExercisePlayer(exercise: exercise);
    final tips = _Tips(exercise);
    return Scaffold(
      appBar: AppBar(title: FittedBox(child: Text(exercise.title))),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 740) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: player),
                        const SizedBox(width: 32),
                        Expanded(child: tips),
                      ],
                    );
                  }
                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 530),
                    child: Column(
                      children: [player, const SizedBox(height: 22), tips],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips(this.exercise);
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exercise.muscles,
          style: label.copyWith(color: colors.primary, fontSize: 14),
        ),
        const SizedBox(height: 4),
        const Text('Как выполнять', style: heading),
        const SizedBox(height: 14),
        for (int i = 0; i < exercise.steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: colors.primary,
                  child: Text(
                    '${i + 1}',
                    style: label.copyWith(
                      fontSize: 13,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    exercise.steps[i],
                    style: const TextStyle(fontSize: 15, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF382D2E) : const Color(0xFFFFEEE3),
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Частая ошибка',
                style: label.copyWith(
                  color: dark
                      ? const Color(0xFFFFB588)
                      : const Color(0xFFA93D0B),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                exercise.mistake,
                style: const TextStyle(fontSize: 14, height: 1.45),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
