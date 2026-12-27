import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/workout_store.dart';
import '../models/workout.dart';
import '../style.dart';

/// Показывает рекорды за всё время. Каждая строка открывает исходную запись.
class PersonalRecords extends StatelessWidget {
  const PersonalRecords({
    super.key,
    required this.store,
    required this.onOpen,
    this.initiallyExpanded = false,
  });

  final WorkoutStore store;
  final ValueChanged<Workout> onOpen;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final records = store.records;
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: const PageStorageKey('records'),
        initiallyExpanded: initiallyExpanded,
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: colors.primary,
        collapsedIconColor: colors.onSurfaceVariant,
        leading: const CircleAvatar(
          radius: 18,
          backgroundColor: Color(0xFFFFF1D2),
          child: Icon(Icons.emoji_events_rounded, color: Color(0xFFBD6A00)),
        ),
        title: const Text('Личные рекорды', style: label),
        children: [
          const Divider(height: 1, indent: 16, endIndent: 16),
          _row(
            colors: colors,
            title: 'Длительность',
            item: records.longest,
            value: (w) => durationText(w.durationMinutes),
            hint: 'Добавьте первую тренировку',
          ),
          _row(
            colors: colors,
            title: 'Дистанция',
            item: records.farthest,
            value: (w) => '${distanceText(w.distanceKm!)} км',
            hint: 'Укажите километры в тренировке',
          ),
          _row(
            colors: colors,
            title: 'Темп бега',
            item: records.fastestRun,
            value: (w) => '${paceText(w.paceMinPerKm!)} мин/км',
            hint: 'Запишите пробежку с дистанцией',
          ),
        ],
      ),
    );
  }

  Widget _row({
    required ColorScheme colors,
    required String title,
    required Workout? item,
    required String Function(Workout) value,
    required String hint,
  }) {
    return ListTile(
      onTap: item == null ? null : () => onOpen(item),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      title: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          Text(title, style: label),
          if (item != null)
            Text(value(item), style: label.copyWith(color: colors.primary)),
        ],
      ),
      subtitle: Text(
        item == null
            ? hint
            : '${item.type.title}, ${DateFormat('d MMM y', 'ru').format(item.date)}',
        style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
      ),
      trailing: item == null
          ? null
          : const Icon(Icons.chevron_right_rounded, size: 20),
    );
  }
}
