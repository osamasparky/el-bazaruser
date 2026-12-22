import 'dart:async';

import 'package:zeina/_core/_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class TimerCountdown extends HookConsumerWidget {
  const TimerCountdown({
    required this.duration,
    required this.color,
    super.key,
  });

  final Color color;
  final Duration duration;

  String formateDays(int timeInSeconds) {
    final days = (timeInSeconds / 86400).floor();

    return '$days';
  }

  String formateHours(int timeInSeconds) {
    final hours = ((timeInSeconds % 86400) / 3600).floor();

    return '$hours';
  }

  String formateMinutes(int timeInSeconds) {
    final minutes = ((timeInSeconds % 3600) / 60).floor();

    return ' $minutes';
  }

  String formateSeconds(int timeInSeconds) {
    final seconds = timeInSeconds % 60;

    return '$seconds';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = useState<Timer?>(null);

    /// Converted duration to seconds
    final seconds = useState(duration.inSeconds);

    /// Start countdown
    final startCountdown = useCallback(() {
      timer.value = Timer.periodic(1.seconds, (timer) {
        /// Cancel timer if seconds is 0
        if (seconds.value == 0) return timer.cancel();

        /// else Decrement seconds
        seconds.value--;
      });
    });

    useEffect(() {
      startCountdown();
      return timer.value?.cancel;
    }, const []);

    return Row(
      children: [
        TimeContainer(
          subTitle: context.tr.timerDay,
          color: color,
          text: Text(
            formateDays(seconds.value),
            style: context.textTheme.labelMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
        TimeContainer(
          subTitle: context.tr.timerHour,
          color: color,
          text: Text(
            formateHours(seconds.value),
            style: context.textTheme.labelMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
        TimeContainer(
          subTitle: context.tr.timerMinute,
          color: color,
          text: Text(
            formateMinutes(seconds.value),
            style: context.textTheme.labelMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
        TimeContainer(
          subTitle: context.tr.timerSecond,
          color: color,
          text: Text(
            formateSeconds(seconds.value),
            style: context.textTheme.labelMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

class TimeContainer extends StatelessWidget {
  const TimeContainer({
    super.key,
    required this.text,
    required this.color,
    required this.subTitle,
  });

  final Color color;
  final Widget text;
  final String subTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: 48,
      margin: const EdgeInsets.all(2),
      // El-Bazar: a thin line, no shadow.
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.surfaceContainerHighest),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            text,
            Text(
              subTitle,
              maxLines: 1,
              style: context.textTheme.labelSmall!.copyWith(color: context.colors.onSurfaceVariant, height: 1.1),
            ),
          ],
        ),
      ),
    );
  }
}
