import 'package:flutter/material.dart';
import '../../../core/animations/motion_utils.dart';

class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({
    super.key,
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 850),
    this.prefix = '',
    this.suffix = '',
    this.reduceMotion = false,
  });

  final int value;
  final TextStyle style;
  final Duration duration;
  final String prefix;
  final String suffix;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = MotionUtils.duration(
      context,
      duration,
      override: reduceMotion,
    );

    if (effectiveDuration == Duration.zero) {
      return Text('$prefix$value$suffix', style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: effectiveDuration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedVal, _) {
        return Text(
          '$prefix${animatedVal.round()}$suffix',
          style: style,
        );
      },
    );
  }
}
