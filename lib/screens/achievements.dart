import 'package:material_ui/material_ui.dart';

import '../models/achievement.dart';
import '../style.dart';

class Achievements extends StatelessWidget {
  const Achievements({super.key, required this.items});
  final List<Achievement> items;

  @override
  Widget build(BuildContext context) {
    final earned = items.where((item) => item.earned).length;
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const CircleAvatar(
          radius: 18,
          backgroundColor: Color(0xFFE2ECFF),
          child: Icon(
            Icons.workspace_premium_rounded,
            color: Color(0xFF2454D8),
          ),
        ),
        title: const Text('Достижения', style: label),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$earned из ${items.length}',
              style: label.copyWith(color: colors.primary, fontSize: 13),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => Dialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 14, 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Достижения', style: heading),
                        ),
                        IconButton(
                          tooltip: 'Закрыть',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    for (final item in items) _Medal(item),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal(this.item);
  final Achievement item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final earned = item.earned;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 6, 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: earned
                ? const Color(0xFFFFE6A6)
                : colors.surfaceContainerHighest,
            child: Icon(
              earned
                  ? Icons.workspace_premium_rounded
                  : Icons.lock_outline_rounded,
              color: earned ? const Color(0xFFA45200) : colors.onSurfaceVariant,
              size: earned ? 30 : 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: label),
                const SizedBox(height: 3),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  children: [
                    Text(
                      item.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      earned
                          ? 'Получено'
                          : '${distanceText(item.current.toDouble())} / ${item.target}',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: item.progress,
                  backgroundColor: colors.outlineVariant,
                  color: earned ? const Color(0xFFF2A135) : colors.primary,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
