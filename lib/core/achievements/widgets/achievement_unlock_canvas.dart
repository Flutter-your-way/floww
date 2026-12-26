import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/widgets/effects/confetti_burst.dart';
import 'package:floww/config/widgets/painters/medal_painter.dart';
import 'package:floww/core/achievements/models/achievement_unlock_frame.dart';
import 'package:floww/core/achievements/models/achievement_unlock_layout.dart';
import 'package:floww/core/achievements/widgets/achievement_medal_art.dart';
import 'package:floww/core/achievements/widgets/achievement_medal_solid.dart';

class AchievementUnlockCanvas extends StatefulWidget {
  const AchievementUnlockCanvas({
    super.key,
    required this.repaint,
    required this.frameOf,
    required this.art,
    required this.base,
    required this.shine,
    required this.confetti,
    this.page,
  });

  final Listenable repaint;
  final AchievementUnlockFrame Function() frameOf;
  final AchievementMedalArt art;
  final Color base;
  final Color shine;
  final ConfettiPainter confetti;
  final ui.Image? page;

  @override
  State<AchievementUnlockCanvas> createState() =>
      _AchievementUnlockCanvasState();
}

class _AchievementUnlockCanvasState extends State<AchievementUnlockCanvas> {
  late final AchievementMedalSolid _medal = AchievementMedalSolid(
    art: widget.art,
    shine: widget.shine,
    shade: widget.base,
  );

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        isComplex: true,
        willChange: true,
        painter: _UnlockPainter(
          repaint: widget.repaint,
          frameOf: widget.frameOf,
          base: widget.base,
          medal: _medal,
          confetti: widget.confetti,
          page: widget.page,
        ),
      ),
    );
  }
}

class _UnlockPainter extends CustomPainter {
  const _UnlockPainter({
    required Listenable repaint,
    required this.frameOf,
    required this.base,
    required this.medal,
    required this.confetti,
    required this.page,
  }) : super(repaint: repaint);

  final AchievementUnlockFrame Function() frameOf;
  final Color base;
  final AchievementMedalSolid medal;
  final ConfettiPainter confetti;
  final ui.Image? page;

  static const double _pageRecede = 0.05;
  static const double _haloReach = 1.7;
  static const double _ringStart = 0.96;
  static const double _ringReach = 0.55;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = frameOf();
    final layout = AchievementUnlockLayout.of(size);

    _paintBackdrop(canvas, size, frame.dim);
    _paintHalo(canvas, layout, frame.glow);
    _paintRing(canvas, layout, frame.ring);
    confetti.paint(canvas, size);
    medal.paint(canvas, layout.center, layout.medal, frame);
  }

  void _paintBackdrop(Canvas canvas, Size size, double dim) {
    final page = this.page;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = base.withValues(alpha: page == null ? dim : 1),
    );
    if (page == null || dim >= 1) return;
    canvas.drawImageRect(
      page,
      Rect.fromLTWH(0, 0, page.width.toDouble(), page.height.toDouble()),
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width * (1 - dim * _pageRecede),
        height: size.height * (1 - dim * _pageRecede),
      ),
      Paint()
        ..color = base.withValues(alpha: 1 - dim)
        ..filterQuality = FilterQuality.low,
    );
  }

  void _paintHalo(Canvas canvas, AchievementUnlockLayout layout, double glow) {
    if (glow <= 0) return;
    final color = medal.art.metal[1];
    final reach = layout.medal * _haloReach;
    canvas.drawCircle(
      layout.center,
      reach,
      Paint()
        ..shader = ui.Gradient.radial(
          layout.center,
          reach,
          [
            color.withValues(alpha: AppOpacity.barGlow * glow),
            color.withValues(alpha: AppOpacity.innerGlow * glow),
            color.withValues(alpha: 0),
          ],
          const [0, 0.42, 1],
        ),
    );
  }

  void _paintRing(Canvas canvas, AchievementUnlockLayout layout, double ring) {
    if (ring <= 0 || ring >= 1) return;
    canvas.drawPath(
      MedalPainter.pathOf(
        medal.art.shape,
        layout.center,
        layout.medal / 2 * (_ringStart + ring * _ringReach),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = AppSizes.s2 * (1 - ring) + AppSizes.hairline
        ..color = medal.art.metal[0].withValues(
          alpha: (1 - ring) * AppOpacity.mutedIcon,
        ),
    );
  }

  @override
  bool shouldRepaint(_UnlockPainter oldDelegate) =>
      oldDelegate.base != base ||
      oldDelegate.medal != medal ||
      oldDelegate.page != page;
}
