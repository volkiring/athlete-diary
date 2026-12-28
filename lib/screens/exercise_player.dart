import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../style.dart';

class ExercisePlayer extends StatefulWidget {
  const ExercisePlayer({super.key, required this.exercise});
  final Exercise exercise;

  @override
  State<ExercisePlayer> createState() => _ExercisePlayerState();
}

class _ExercisePlayerState extends State<ExercisePlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  bool slow = false;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (!WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_clock.isAnimating) {
        _clock.stop();
      } else {
        _clock.repeat();
      }
    });
  }

  void _changeSpeed() {
    setState(() {
      slow = !slow;
      _clock.duration = Duration(seconds: slow ? 8 : 4);
      if (_clock.isAnimating) _clock.repeat();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _clock,
        // Картинка загружается один раз, с каждым кадром меняется только её положение.
        child: Image.asset(
          widget.exercise.animation,
          fit: BoxFit.fill,
          excludeFromSemantics: true,
        ),
        builder: (context, sheet) {
          final time = _clock.value;
          final phase = time < 0.5 ? 0 : 1;
          // Первая половина повтора идёт от кадра 0 до 35, вторая — обратно.
          final progress = phase == 0 ? time * 2 : (1 - time) * 2;
          final frame = (Curves.easeInOutSine.transform(progress) * 35).round();
          final playing = _clock.isAnimating;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ColoredBox(
                color: studioColor(context),
                child: AspectRatio(
                  aspectRatio: 1.5,
                  child: ClipRect(
                    child: FractionallySizedBox(
                      widthFactor: 6,
                      heightFactor: 6,
                      alignment: Alignment(
                        (frame % 6) * 2 / 5 - 1,
                        (frame ~/ 6) * 2 / 5 - 1,
                      ),
                      child: sheet,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 0),
                child: Row(
                  children: [
                    IconButton.filled(
                      tooltip: playing ? 'Пауза' : 'Воспроизвести',
                      onPressed: _toggle,
                      icon: Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(widget.exercise.phases[phase], style: label),
                    ),
                    TextButton.icon(
                      onPressed: _changeSpeed,
                      icon: const Icon(Icons.speed_rounded, size: 20),
                      label: Text(slow ? '0,5×' : '1×', style: label),
                    ),
                  ],
                ),
              ),
              Slider(
                value: time,
                semanticFormatterCallback: (v) =>
                    '${(v * 100).round()} % повтора',
                onChanged: (v) => setState(() => _clock.value = v),
              ),
            ],
          );
        },
      ),
    );
  }
}
