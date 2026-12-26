import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_typography.dart';

class AchievementXpReels extends StatefulWidget {
  const AchievementXpReels({
    super.key,
    required this.progress,
    required this.amount,
    required this.unit,
    required this.metal,
    required this.shine,
  });

  final Animation<double> progress;
  final String amount;
  final String unit;
  final List<Color> metal;
  final Color shine;

  @override
  State<AchievementXpReels> createState() => _AchievementXpReelsState();
}

class _AchievementXpReelsState extends State<AchievementXpReels> {
  _XpGlyphs? _glyphs;

  void _layOut() {
    _glyphs?.dispose();
    _glyphs = _XpGlyphs(
      amount: widget.amount,
      unit: widget.unit,
      ink: widget.shine,
      scaler: MediaQuery.textScalerOf(context),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _layOut();
  }

  @override
  void didUpdateWidget(AchievementXpReels oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.amount == widget.amount &&
        oldWidget.unit == widget.unit &&
        oldWidget.shine == widget.shine) {
      return;
    }
    _layOut();
  }

  @override
  void dispose() {
    _glyphs?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glyphs = _glyphs!;

    return CustomPaint(
      size: glyphs.size,
      painter: _XpReelsPainter(
        progress: widget.progress,
        glyphs: glyphs,
        metal: widget.metal,
        shine: widget.shine,
      ),
    );
  }
}

class _XpSlot {
  const _XpSlot({required this.x, this.still, this.digit = 0, this.order = 0});

  final double x;
  final TextPainter? still;
  final int digit;
  final int order;
}

class _XpGlyphs {
  _XpGlyphs({
    required String amount,
    required String unit,
    required Color ink,
    required TextScaler scaler,
  }) {
    TextPainter layOut(String text, TextStyle style) => TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(color: ink),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();

    final number = AppTypography.heading3SmallBold.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    digits = [for (var i = 0; i < 10; i++) layOut('$i', number)];
    suffix = layOut(unit, AppTypography.bodyMediumBold);

    var x = 0.0;
    for (final character in amount.characters) {
      final digit = int.tryParse(character);
      if (digit != null) {
        slots.add(_XpSlot(x: x, digit: digit, order: reelCount++));
        x += digits.first.width;
        continue;
      }
      final still = layOut(character, number);
      slots.add(_XpSlot(x: x, still: still));
      x += still.width;
    }

    const baseline = TextBaseline.alphabetic;
    suffixOffset = Offset(
      x + AppSpacing.xs,
      digits.first.computeDistanceToActualBaseline(baseline) -
          suffix.computeDistanceToActualBaseline(baseline),
    );
    size = Size(suffixOffset.dx + suffix.width, digits.first.height);
  }

  final List<_XpSlot> slots = [];
  late final List<TextPainter> digits;
  late final TextPainter suffix;
  late final Offset suffixOffset;
  late final Size size;
  int reelCount = 0;

  void dispose() {
    for (final digit in digits) {
      digit.dispose();
    }
    for (final slot in slots) {
      slot.still?.dispose();
    }
    suffix.dispose();
  }
}

class _XpReelsPainter extends CustomPainter {
  _XpReelsPainter({
    required this.progress,
    required this.glyphs,
    required this.metal,
    required this.shine,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final _XpGlyphs glyphs;
  final List<Color> metal;
  final Color shine;

  static const double _firstLock = 0.6;
  static const double _edge = 0.16;
  static const double _polish = 0.6;
  static const double _bandRatio = 0.35;
  static const double _bandSlant = 0.4;

  double _travelled(_XpSlot slot, double roll) {
    final last = glyphs.reelCount - 1;
    final lock = last == 0
        ? 1.0
        : ui.lerpDouble(_firstLock, 1, slot.order / last)!;
    final loops = slot.order == last ? 2 : 1;
    final turned = AppMotion.unlockXpReelCurve.transform(
      (roll / lock).clamp(0.0, 1.0),
    );
    return (loops * glyphs.digits.length + slot.digit) * turned;
  }

  void _paintReel(Canvas canvas, _XpSlot slot, double roll) {
    final travelled = _travelled(slot, roll);
    final step = travelled.floor();
    final shift = travelled - step;
    final count = glyphs.digits.length;
    final height = glyphs.size.height;
    glyphs.digits[step % count].paint(canvas, Offset(slot.x, -shift * height));
    if (shift == 0) return;
    glyphs.digits[(step + 1) % count].paint(
      canvas,
      Offset(slot.x, (1 - shift) * height),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final value = progress.value;
    final roll = AppMotion.unlockXpCount.transform(value);
    final done = AppMotion.unlockXpDone.transform(value);
    final bounds = Offset.zero & size;

    canvas.saveLayer(bounds, Paint());
    canvas.clipRect(bounds);
    for (final slot in glyphs.slots) {
      if (slot.still == null) _paintReel(canvas, slot, roll);
    }
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(
          bounds.topCenter,
          bounds.bottomCenter,
          [
            shine.withValues(alpha: 0),
            shine,
            shine,
            shine.withValues(alpha: 0),
          ],
          const [0, _edge, 1 - _edge, 1],
        ),
    );
    for (final slot in glyphs.slots) {
      slot.still?.paint(canvas, Offset(slot.x, 0));
    }
    glyphs.suffix.paint(canvas, glyphs.suffixOffset);
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.srcIn
        ..shader = ui.Gradient.linear(
          bounds.topCenter,
          bounds.bottomCenter,
          [Color.lerp(metal[0], shine, _polish)!, metal[0], metal[1]],
          const [_edge, 0.5, 1 - _edge],
        ),
    );
    if (done > 0 && done < 1) _paintShine(canvas, bounds, done);
    canvas.restore();
  }

  void _paintShine(Canvas canvas, Rect bounds, double done) {
    final band = bounds.width * _bandRatio;
    final center = ui.lerpDouble(-band, bounds.width + band, done)!;
    final slant = Offset(band, bounds.height * _bandSlant);
    final middle = Offset(center, bounds.center.dy);
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = ui.Gradient.linear(
          middle - slant,
          middle + slant,
          [
            shine.withValues(alpha: 0),
            shine.withValues(alpha: AppOpacity.frostedDialog),
            shine.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_XpReelsPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.glyphs != glyphs ||
      oldDelegate.metal != metal ||
      oldDelegate.shine != shine;
}
