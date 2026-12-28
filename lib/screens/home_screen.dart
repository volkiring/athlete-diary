import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/workout_store.dart';
import '../models/workout.dart';
import '../style.dart';
import 'achievements.dart';
import 'add_workout_screen.dart';
import 'exercise_library.dart';
import 'personal_records.dart';
import 'summary.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});
  final WorkoutStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WorkoutType? _filter;

  Future<void> _openForm([Workout? item]) async {
    final saved = await Navigator.push<Workout>(
      context,
      MaterialPageRoute(
        builder: (_) => AddWorkoutScreen(store: widget.store, workout: item),
      ),
    );
    if (!mounted || saved == null) return;
    // Новая запись должна быть видна даже при другом выбранном фильтре.
    if (_filter != null && saved.type != _filter) {
      setState(() => _filter = null);
    }
  }

  Future<void> _delete(Workout item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить тренировку?', style: heading),
        content: Text(
          '${item.type.title}, ${DateFormat('d MMMM y', 'ru').format(item.date)}, '
          '${item.durationMinutes} мин. Запись нельзя будет восстановить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Удалить',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await widget.store.remove(item.id);
    } catch (_) {
      if (mounted) showSaveError(context);
    }
  }

  Future<void> _toggleTheme() async {
    try {
      await widget.store.toggleTheme();
    } catch (_) {
      if (mounted) showSaveError(context);
    }
  }

  Widget _historyTitle() {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('История', style: heading),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 2,
          child: PopupMenuButton<WorkoutType>(
            tooltip: 'Фильтр по виду спорта',
            onSelected: (type) => setState(() => _filter = type),
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () => setState(() => _filter = null),
                child: const Text('Все виды'),
              ),
              for (final type in WorkoutType.values)
                PopupMenuItem(value: type, child: Text(type.title)),
            ],
            child: SizedBox(
              height: 48,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _filter?.title ?? 'Все виды',
                      overflow: TextOverflow.ellipsis,
                      style: label.copyWith(
                        color: colors.primary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: colors.primary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _history({required bool wide}) {
    final items = widget.store.history(type: _filter);
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: 1 + (items.isEmpty ? 1 : items.length),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            children: [
              if (!wide) ...[
                Summary(store: widget.store),
                const SizedBox(height: 12),
                const ExerciseLink(),
                const SizedBox(height: 8),
                Achievements(items: widget.store.achievements),
                const SizedBox(height: 8),
                PersonalRecords(store: widget.store, onOpen: _openForm),
                const SizedBox(height: 8),
              ],
              _historyTitle(),
              const SizedBox(height: 6),
            ],
          );
        }
        if (items.isEmpty) {
          return _EmptyHistory(
            filter: _filter,
            onReset: () => setState(() => _filter = null),
          );
        }
        final item = items[index - 1];
        return _WorkoutTile(
          key: ValueKey(item.id),
          item: item,
          onEdit: () => _openForm(item),
          onDelete: () => _delete(item),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;
    final colors = Theme.of(context).colorScheme;
    final addButton = FilledButton.icon(
      onPressed: () => _openForm(),
      icon: const Icon(Icons.add_rounded, size: 24),
      label: const Text('Добавить тренировку'),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 1020 : 540),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 18),
              child: ListenableBuilder(
                listenable: widget.store,
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: wide ? 20 : 12),
                      child: Row(
                        children: [
                          Image.asset('assets/mark.png', width: 36, height: 36),
                          const SizedBox(width: 11),
                          Expanded(
                            child: FittedBox(
                              alignment: Alignment.centerLeft,
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Дневник',
                                style: heading.copyWith(fontSize: 26),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FittedBox(
                              alignment: Alignment.centerRight,
                              fit: BoxFit.scaleDown,
                              child: Text(
                                DateFormat(
                                  'd MMMM, EEE',
                                  'ru',
                                ).format(DateTime.now()),
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: widget.store.darkMode
                                ? 'Светлая тема'
                                : 'Тёмная тема',
                            onPressed: _toggleTheme,
                            icon: Icon(
                              widget.store.darkMode
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (wide)
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 45,
                              child: ListView(
                                primary: false,
                                children: [
                                  Summary(store: widget.store),
                                  const SizedBox(height: 20),
                                  addButton,
                                  const SizedBox(height: 20),
                                  const ExerciseLink(),
                                  const SizedBox(height: 10),
                                  Achievements(
                                    items: widget.store.achievements,
                                  ),
                                  const SizedBox(height: 10),
                                  PersonalRecords(
                                    store: widget.store,
                                    onOpen: _openForm,
                                    initiallyExpanded: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 36),
                            Expanded(flex: 55, child: _history(wide: true)),
                          ],
                        ),
                      )
                    else ...[
                      Expanded(child: _history(wide: false)),
                      const SizedBox(height: 8),
                      addButton,
                      const SizedBox(height: 16),
                    ],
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

class _WorkoutTile extends StatelessWidget {
  const _WorkoutTile({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });
  final Workout item;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final date = DateFormat('d MMM y', 'ru').format(item.date);
    final pace = item.paceMinPerKm;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          background: Container(
            padding: const EdgeInsets.only(right: 20),
            alignment: Alignment.centerRight,
            color: Theme.of(context).colorScheme.error,
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          confirmDismiss: (_) async {
            // После записи на диск список обновит само хранилище.
            await onDelete();
            return false;
          },
          child: Material(
            color: colors.surface,
            child: InkWell(
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 2, 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SportIcon(item.type),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.type.title,
                            style: label.copyWith(fontSize: 17),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            date,
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            children: [
                              Text(
                                '${item.durationMinutes} мин',
                                style: label.copyWith(fontSize: 14),
                              ),
                              if (item.distanceKm != null)
                                Text(
                                  '${distanceText(item.distanceKm!)} км',
                                  style: label.copyWith(fontSize: 14),
                                ),
                              if (pace != null)
                                Text(
                                  '${paceText(pace)} мин/км',
                                  style: label.copyWith(fontSize: 14),
                                ),
                            ],
                          ),
                          if (item.note.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              item.note,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Действия',
                      icon: Icon(
                        Icons.more_horiz,
                        color: colors.onSurfaceVariant,
                      ),
                      onSelected: (action) =>
                          action == 'edit' ? onEdit() : onDelete(),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Изменить')),
                        PopupMenuItem(value: 'delete', child: Text('Удалить')),
                      ],
                    ),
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

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.filter, required this.onReset});
  final WorkoutType? filter;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 32, 12, 16),
      child: Column(
        children: [
          Icon(
            filter == null
                ? Icons.sports_score_rounded
                : Icons.filter_alt_off_outlined,
            size: 48,
            color: colors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            filter == null
                ? 'Пока нет тренировок'
                : 'Таких тренировок пока нет',
            textAlign: TextAlign.center,
            style: label.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 6),
          if (filter == null)
            Text(
              'Добавьте первое занятие, чтобы\nначать отслеживать прогресс.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            )
          else
            TextButton(onPressed: onReset, child: const Text('Показать все')),
        ],
      ),
    );
  }
}
