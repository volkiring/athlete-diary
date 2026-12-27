import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../style.dart';

/// Семь столбцов от самого раннего дня до сегодняшнего.
class ActivityChart extends StatelessWidget {
  const ActivityChart({super.key, required this.minutes});
  final Map<DateTime, int> minutes;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = minutes.values.fold(0, (sum, n) => sum + n);
    // Делитель минимум 1, даже когда вся неделя была без занятий.
    final peak = minutes.values.fold(1, math.max);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(child: Text('Активность за 7 дней', style: label)),
              const SizedBox(width: 8),
              Text('$total мин', style: label.copyWith(color: colors.primary)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final day in minutes.entries)
                Expanded(child: _bar(context, day.key, day.value, peak)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, DateTime date, int value, int peak) {
    final colors = Theme.of(context).colorScheme;
    final today = date == minutes.keys.last;
    final color = today ? const Color(0xFFFF8954) : colors.primary;
    final dateText = DateFormat('d MMMM', 'ru').format(date);
    return Tooltip(
      message: '$dateText, $value мин',
      triggerMode: TooltipTriggerMode.tap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (value > 0)
            FittedBox(
              child: Text('$value', style: label.copyWith(fontSize: 12)),
            ),
          const SizedBox(height: 4),
          Container(
            width: 21,
            height: value == 0 ? 3 : math.max(4, 48 * value / peak),
            decoration: BoxDecoration(
              color: value == 0 ? colors.outlineVariant : color,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            DateFormat('EE', 'ru').format(date),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: today ? colors.onSurface : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
