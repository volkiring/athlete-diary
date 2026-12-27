import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../data/workout_store.dart';
import '../models/workout.dart';
import '../style.dart';

/// Одна форма для двух сценариев. Если workout задан, заполняем его данными.
class AddWorkoutScreen extends StatefulWidget {
  const AddWorkoutScreen({super.key, required this.store, this.workout});
  final WorkoutStore store;
  final Workout? workout;

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late WorkoutType _type;
  late DateTime _date;
  late final TextEditingController _duration;
  late final TextEditingController _distance;
  late final TextEditingController _note;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.workout;
    _type = item?.type ?? WorkoutType.running;
    _date = item?.date ?? DateUtils.dateOnly(DateTime.now());
    _duration = TextEditingController(text: item?.durationMinutes.toString());
    _distance = TextEditingController(
      text: item?.distanceKm
          ?.toString()
          .replaceAll('.', ',')
          .replaceFirst(RegExp(r',0$'), ''),
    );
    _note = TextEditingController(text: item?.note);
  }

  @override
  void dispose() {
    _duration.dispose();
    _distance.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  String? _checkMinutes(String? value) {
    final minutes = int.tryParse(value?.trim() ?? '', radix: 10);
    if (minutes == null || minutes < 1 || minutes > 1440) {
      return 'Введите целое число от 1 до 1440';
    }
    return null;
  }

  String? _checkDistance(String? value) {
    final text = value?.trim().replaceAll(',', '.') ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{1,5}(\.\d{1,3})?$').hasMatch(text) ||
        double.parse(text) <= 0) {
      return 'Укажите километры, например 5,25';
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final km = _distance.text.trim().replaceAll(',', '.');
    final workout = Workout(
      id:
          widget.workout?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      type: _type,
      date: _date,
      durationMinutes: int.parse(_duration.text.trim()),
      distanceKm: km.isEmpty ? null : double.parse(km),
      note: _note.text.trim(),
    );

    setState(() => _saving = true);
    try {
      await widget.store.save(workout);
      if (mounted) Navigator.pop(context, workout);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSaveError(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.workout != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Изменить тренировку' : 'Новая тренировка'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Form(
              key: _formKey,
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(20),
                children: [
                  const Text('Вид тренировки', style: label),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<WorkoutType>(
                    key: const Key('type'),
                    initialValue: _type,
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(16),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: [
                      for (final type in WorkoutType.values)
                        DropdownMenuItem(
                          value: type,
                          child: Row(
                            children: [
                              SportIcon(type, size: 34),
                              const SizedBox(width: 12),
                              Expanded(child: Text(type.title)),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (type) => setState(() => _type = type!),
                  ),
                  const SizedBox(height: 20),
                  const Text('Дата', style: label),
                  const SizedBox(height: 8),
                  InkWell(
                    key: const Key('date'),
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.calendar_today_outlined,
                          size: 21,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        suffixIcon: const Icon(Icons.chevron_right_rounded),
                      ),
                      child: Text(
                        DateFormat('d MMMM y', 'ru').format(_date),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Длительность, мин', style: label),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('duration'),
                    controller: _duration,
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: 'Например, 45'),
                    validator: _checkMinutes,
                  ),
                  const SizedBox(height: 20),
                  const Text('Дистанция, км', style: label),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('distance'),
                    controller: _distance,
                    textInputAction: TextInputAction.next,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Необязательно',
                    ),
                    validator: _checkDistance,
                  ),
                  const SizedBox(height: 20),
                  const Text('Заметка', style: label),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('note'),
                    controller: _note,
                    decoration: const InputDecoration(
                      hintText: 'Как прошла тренировка?',
                    ),
                    minLines: 2,
                    maxLines: 5,
                    maxLength: 500,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(editing ? 'Сохранить изменения' : 'Сохранить'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
