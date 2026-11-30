import 'package:flutter/material.dart';

class HeroTitleText extends StatelessWidget {
  const HeroTitleText({
    super.key,
    required this.text,
    required this.style,
    this.maxLines = 4,
    this.minScale = 0.6,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final double minScale;

  double _scaleFor(
    double maxWidth,
    TextScaler scaler,
    TextDirection direction,
  ) {
    var widest = 0.0;
    for (final word in text.split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    if (widest <= maxWidth || widest == 0) return 1;
    return (maxWidth / widest).clamp(minScale, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final fontSize = style.fontSize;
        final scale = fontSize == null
            ? 1.0
            : _scaleFor(constraints.maxWidth, scaler, direction);
        return Text(
          text,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: scale == 1
              ? style
              : style.copyWith(fontSize: fontSize! * scale),
        );
      },
    );
  }
}
