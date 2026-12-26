import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';

class ConfettiBurst extends StatelessWidget {
  const ConfettiBurst({
    super.key,
    required this.animation,
    required this.origin,
    this.palette,
  });

  final Animation<double> animation;
  final Alignment origin;
  final List<Color>? palette;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: ConfettiPainter(
            progress: animation,
            origin: origin,
            palette:
                palette ??
                [
                  colors.primary,
                  colors.primaryAlt,
                  colors.textPrimary,
                  colors.accentOrange,
                  colors.accentViolet,
                  colors.hydrationAccent,
                ],
          ),
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.angle,
    required this.speed,
    required this.spin,
    required this.tumble,
    required this.sway,
    required this.delay,
    required this.width,
    required this.height,
    required this.colorIndex,
    required this.round,
  });

  final double angle;
  final double speed;
  final double spin;
  final double tumble;
  final double sway;
  final double delay;
  final double width;
  final double height;
  final int colorIndex;
  final bool round;
}

class ConfettiPainter extends CustomPainter {
  ConfettiPainter({
    required this.progress,
    required this.origin,
    required this.palette,
    this.count = defaultCount,
  }) : super(repaint: progress);

  static const int defaultCount = 72;
  static const int maxCount = 130;
  static const int _seed = 7;
  static const double _fan = math.pi * 1.15;
  static const double _flight = 1.7;
  static const double _drag = 2.4;
  static const double _launch = 2.2;
  static const double _gravity = 0.55;
  static const double _swayReach = 0.025;
  static const double _fadeFrom = 0.72;
  static const double _maxDelay = 0.1;
  static const List<double> _widths = [AppSizes.s6, AppSizes.s8];
  static const List<double> _heights = [AppSizes.s10, AppSizes.s12];

  static final List<_ConfettiPiece> _pieces = _generate();

  final Animation<double> progress;
  final Alignment origin;
  final List<Color> palette;
  final int count;

  static List<_ConfettiPiece> _generate() {
    final random = math.Random(_seed);
    return [
      for (var i = 0; i < maxCount; i++)
        _ConfettiPiece(
          angle: -math.pi / 2 + (random.nextDouble() - 0.5) * _fan,
          speed: 0.45 + random.nextDouble() * 0.85,
          spin: (random.nextDouble() - 0.5) * 16,
          tumble: 4 + random.nextDouble() * 10,
          sway: 2 + random.nextDouble() * 4,
          delay: random.nextDouble() * _maxDelay,
          width: _widths[i % _widths.length],
          height: _heights[(i ~/ 2) % _heights.length],
          colorIndex: i,
          round: i % 4 == 0,
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1 || palette.isEmpty) return;

    final start = origin.alongSize(size);
    final unit = size.shortestSide;
    final paint = Paint();

    for (final piece in _pieces.take(count)) {
      final local = ((t - piece.delay) / (1 - piece.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;

      final tau = local * _flight;
      final travel = (1 - math.exp(-_drag * tau)) / _drag;
      final velocity = piece.speed * unit * _launch;
      final x =
          start.dx +
          math.cos(piece.angle) * velocity * travel +
          math.sin(tau * piece.sway) * unit * _swayReach;
      final y =
          start.dy +
          math.sin(piece.angle) * velocity * travel +
          _gravity * unit * tau * tau;
      final opacity = local < _fadeFrom
          ? 1.0
          : 1 - (local - _fadeFrom) / (1 - _fadeFrom);

      paint.color = palette[piece.colorIndex % palette.length].withValues(
        alpha: opacity.clamp(0.0, 1.0),
      );

      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * tau)
        ..scale(1, math.cos(piece.tumble * tau));

      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: piece.width,
        height: piece.round ? piece.width : piece.height,
      );
      if (piece.round) {
        canvas.drawOval(rect, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(AppSizes.s1)),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) =>
      oldDelegate.origin != origin ||
      oldDelegate.palette != palette ||
      oldDelegate.count != count;
}
