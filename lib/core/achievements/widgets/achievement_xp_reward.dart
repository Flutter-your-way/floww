import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/achievements/widgets/achievement_xp_reels.dart';

class AchievementXpReward extends StatelessWidget {
  const AchievementXpReward({
    super.key,
    required this.progress,
    required this.amount,
    required this.unit,
    required this.metal,
  });

  final Animation<double> progress;
  final String amount;
  final String unit;
  final List<Color> metal;

  static const double _punch = 0.14;
  static const double _boltPunch = 0.25;
  static const double _boltTilt = 0.3;

  double get _kick => math.sin(
    AppMotion.unlockXpPunchCurve.transform(
          AppMotion.unlockXpDone.transform(progress.value),
        ) *
        math.pi,
  );

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _XpBurstPainter(progress: progress, metal: metal),
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, child) =>
            Transform.scale(scale: 1 + _kick * _punch, child: child),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: progress,
              builder: (context, child) => Transform.rotate(
                angle: -_kick * _boltTilt,
                child: Transform.scale(
                  scale: 1 + _kick * _boltPunch,
                  child: child,
                ),
              ),
              child: const AppGlyph(AppIcons.bolt, size: AppIconSizes.sm),
            ),
            SizedBox(width: AppSpacing.xs),
            AchievementXpReels(
              progress: progress,
              amount: amount,
              unit: unit,
              metal: metal,
              shine: context.colors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _XpBurstPainter extends CustomPainter {
  _XpBurstPainter({required this.progress, required this.metal})
    : super(repaint: progress);

  final Animation<double> progress;
  final List<Color> metal;

  static const int _sparks = 12;
  static const double _sparkWidth = 2;
  static const double _sparkLength = AppSpacing.sm;
  static const double _reach = AppSpacing.lg;
  static const double _haloWidth = 0.8;
  static const double _haloHeight = 1.1;

  @override
  void paint(Canvas canvas, Size size) {
    final value = progress.value;
    final shown = AppMotion.unlockXpIn.transform(value);
    if (shown == 0) return;
    final done = AppMotion.unlockXpDone.transform(value);
    final center = size.center(Offset.zero);
    _paintHalo(canvas, size, center, shown, math.sin(done * math.pi));
    if (done > 0 && done < 1) _paintSparks(canvas, size, center, done);
  }

  void _paintHalo(
    Canvas canvas,
    Size size,
    Offset center,
    double shown,
    double flare,
  ) {
    final radius = size.width * _haloWidth;
    final alpha = ui.lerpDouble(
      AppOpacity.innerGlow,
      AppOpacity.innerGlowStrong,
      flare,
    )!;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(1, size.height * _haloHeight / radius)
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, radius, [
            metal[1].withValues(alpha: alpha * shown),
            metal[1].withValues(alpha: 0),
          ]),
      )
      ..restore();
  }

  void _paintSparks(Canvas canvas, Size size, Offset center, double done) {
    final out = Curves.easeOutCubic.transform(done);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _sparkWidth * (1 - done);
    for (var i = 0; i < _sparks; i++) {
      final angle = (i + 0.5) / _sparks * math.pi * 2;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final edge =
          center +
          Offset(
            direction.dx * (size.width / 2 + AppSpacing.lg),
            direction.dy * size.height / 2,
          );
      final far = i.isEven ? 1.0 : 0.6;
      final start = edge + direction * (_reach * out * far);
      paint.color = metal[i % 2].withValues(alpha: 1 - done);
      canvas.drawLine(
        start,
        start + direction * (_sparkLength * far * (1 - done)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_XpBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.metal != metal;
}
