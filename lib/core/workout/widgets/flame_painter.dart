import 'package:flutter/material.dart';

class FlamePainter extends CustomPainter {
  const FlamePainter({
    required this.outerGradient,
    required this.middleGradient,
    required this.coreGradient,
    required this.glowColor,
    required this.glowBlur,
  });

  final Gradient outerGradient;
  final Gradient middleGradient;
  final Gradient coreGradient;
  final Color glowColor;
  final double glowBlur;

  static const double _viewBox = 24;
  static const double _outlineWidth = 1.2;
  static const Rect _bodyBounds = Rect.fromLTRB(0, 2, _viewBox, 22);
  static const Rect _sheenBounds = Rect.fromLTRB(0, 2, _viewBox, 13);

  static Path _bodyPath() => Path()
    ..moveTo(12, 3)
    ..cubicTo(12.6, 6.5, 17.5, 9, 17.5, 14)
    ..arcToPoint(const Offset(6.5, 14), radius: const Radius.circular(5.5))
    ..cubicTo(6.5, 12, 7.3, 10.4, 8.5, 9.5)
    ..cubicTo(8.7, 11, 9.4, 12, 10.3, 12)
    ..cubicTo(11, 10, 10.2, 6.5, 12, 3)
    ..close();

  static Path _corePath() => Path()
    ..moveTo(12, 19)
    ..arcToPoint(const Offset(9.5, 16.5), radius: const Radius.circular(2.5))
    ..cubicTo(9.5, 15, 10.7, 14.5, 12, 12.5)
    ..cubicTo(13.3, 14.5, 14.5, 15, 14.5, 16.5)
    ..arcToPoint(const Offset(12, 19), radius: const Radius.circular(2.5))
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final body = _bodyPath();
    final bodyShader = outerGradient.createShader(_bodyBounds);
    canvas.save();
    canvas.scale(size.width / _viewBox, size.height / _viewBox);
    canvas.drawPath(
      body,
      Paint()
        ..color = glowColor
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          glowBlur * _viewBox / size.width,
        ),
    );
    canvas.drawPath(body, Paint()..shader = bodyShader);
    canvas.drawPath(
      body,
      Paint()
        ..shader = bodyShader
        ..style = PaintingStyle.stroke
        ..strokeWidth = _outlineWidth
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.save();
    canvas.clipPath(body);
    canvas.drawRect(
      _sheenBounds,
      Paint()..shader = middleGradient.createShader(_sheenBounds),
    );
    canvas.restore();
    final core = _corePath();
    canvas.drawPath(
      core,
      Paint()..shader = coreGradient.createShader(core.getBounds()),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(FlamePainter oldDelegate) =>
      oldDelegate.outerGradient != outerGradient ||
      oldDelegate.middleGradient != middleGradient ||
      oldDelegate.coreGradient != coreGradient ||
      oldDelegate.glowColor != glowColor ||
      oldDelegate.glowBlur != glowBlur;
}
