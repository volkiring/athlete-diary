import 'package:material_ui/material_ui.dart';

import '../data/workout_store.dart';
import '../style.dart';
import 'activity_chart.dart';

class Summary extends StatelessWidget {
  const Summary({super.key, required this.store});
  final WorkoutStore store;

  Future<void> _editGoal(BuildContext context) async {
    var goal = store.weeklyGoal;
    final result = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, change) => AlertDialog(
          title: const Text('Цель на неделю', style: heading),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Сколько тренировок вы хотите провести за 7 дней?'),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Уменьшить',
                    onPressed: goal > 1 ? () => change(() => goal--) : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Text(
                    '$goal',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Увеличить',
                    onPressed: goal < 7 ? () => change(() => goal++) : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, goal),
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
    if (result == null || result == store.weeklyGoal) return;
    try {
      await store.setWeeklyGoal(result);
    } catch (_) {
      if (context.mounted) showSaveError(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final done = store.countLastDays(7);
    final reached = done >= store.weeklyGoal;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Ink(
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF213961) : const Color(0xFFDEECFF),
              image: DecorationImage(
                image: AssetImage(
                  dark ? 'assets/trail_night.png' : 'assets/trail.png',
                ),
                alignment: Alignment.centerRight,
                fit: BoxFit.fitHeight,
              ),
            ),
            child: InkWell(
              onTap: () => _editGoal(context),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: .53,
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 168,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                children: [
                                  Text(
                                    reached
                                        ? 'Цель достигнута'
                                        : 'Цель на неделю',
                                    style: label,
                                  ),
                                  const SizedBox(width: 7),
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                    color: colors.primary,
                                    semanticLabel: 'Изменить цель',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '$done',
                                    style: const TextStyle(
                                      fontSize: 44,
                                      height: 1.15,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -1.6,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' из ${store.weeklyGoal}',
                                    style: const TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: store.goalProgress(),
                              borderRadius: BorderRadius.circular(6),
                              minHeight: 8,
                              backgroundColor: dark
                                  ? colors.surface
                                  : Colors.white,
                            ),
                            const SizedBox(height: 9),
                            Text(
                              'За последние 7 дней',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: dark
                                    ? const Color(0xFFD4E4FF)
                                    : const Color(0xFF334F79),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Stat('Всего занятий', '${store.totalCount}'),
                  VerticalDivider(
                    width: 1,
                    indent: 5,
                    endIndent: 5,
                    color: colors.outlineVariant,
                  ),
                  _Stat('Время', durationText(store.totalMinutes)),
                  VerticalDivider(
                    width: 1,
                    indent: 5,
                    endIndent: 5,
                    color: colors.outlineVariant,
                  ),
                  _Stat(
                    'Дистанция',
                    '${distanceText(store.totalDistanceKm)} км',
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, indent: 18, endIndent: 18),
          ActivityChart(minutes: store.activityLast7Days()),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.title, this.value);
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: heading.copyWith(fontSize: 19)),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
