import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';

class AnimatedCountText extends StatelessWidget {
  const AnimatedCountText({
    super.key,
    required this.value,
    this.style,
    this.format,
    this.textAlign,
    this.duration = AppMotion.medium,
    this.curve = AppMotion.expandCurve,
  });

  final Duration duration;
  final Curve curve;
  final num value;
  final TextStyle? style;
  final String Function(int value)? format;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: curve,
      builder: (context, current, child) {
        final rounded = current.round();
        return Text(
          format?.call(rounded) ?? '$rounded',
          style: style,
          textAlign: textAlign,
        );
      },
    );
  }
}

class AnimatedCountLabel extends StatelessWidget {
  const AnimatedCountLabel({
    super.key,
    required this.label,
    this.style,
    this.maxLines,
  });

  static final RegExp _integer = RegExp(r'^\d+$');

  final String label;
  final TextStyle? style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    if (!_integer.hasMatch(label)) {
      return Text(label, style: style, maxLines: maxLines);
    }
    return AnimatedCountText(value: int.parse(label), style: style);
  }
}
