import 'package:flutter/material.dart';

import 'package:floww/config/theme/app_typography.dart';

class HabitEmojiGlyph extends StatelessWidget {
  const HabitEmojiGlyph({
    super.key,
    required this.emoji,
    required this.size,
    this.alignment = Alignment.center,
  });

  static const double _fontScale = 0.64;

  final String emoji;
  final double size;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: Text(
          emoji,
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: AppTypography.bodyLargeSemiBold.copyWith(
            fontSize: size * _fontScale,
            height: 1,
          ),
        ),
      ),
    );
  }
}
