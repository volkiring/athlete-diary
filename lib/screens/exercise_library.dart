import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../style.dart';
import 'exercise_screen.dart';

class ExerciseLink extends StatelessWidget {
  const ExerciseLink({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const CircleAvatar(
          radius: 18,
          backgroundColor: Color(0xFFFFE6D8),
          child: Icon(
            Icons.play_arrow_rounded,
            color: Color(0xFFBD460B),
            size: 28,
          ),
        ),
        title: const Text('Техника упражнений', style: label),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: colors.onSurfaceVariant,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExerciseLibrary()),
        ),
      ),
    );
  }
}

class ExerciseLibrary extends StatelessWidget {
  const ExerciseLibrary({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const FittedBox(child: Text('Техника упражнений'))),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final columns = width >= 660 ? 3 : 2;
                  return Column(
                    children: [
                      for (int i = 0; i < exercises.length; i += columns)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: IntrinsicHeight(
                            child: Row(
                              spacing: 12,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (int j = 0; j < columns; j++)
                                  Expanded(
                                    child: i + j < exercises.length
                                        ? _ExerciseCard(exercises[i + j])
                                        : const SizedBox.shrink(),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        'Сначала освой движение с тренером. Для жима лёжа и приседа со штангой используй страховку. Если почувствуешь боль, остановись.',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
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

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard(this.exercise);
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ExerciseScreen(exercise: exercise)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Ink(
              color: studioColor(context),
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  AspectRatio(
                    aspectRatio: 1.5,
                    child: Image.asset(
                      exercise.preview,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 20,
                        color: Color(0xFF2454D8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.title, style: label.copyWith(height: 1.2)),
                  const SizedBox(height: 5),
                  Text(
                    exercise.muscles,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
