import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_time_picker.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/effects/glass_lens.dart';
import 'package:floww/config/widgets/pickers/floww_time_picker_controller.dart';

class GlassTimeDial extends StatelessWidget {
  const GlassTimeDial({
    super.key,
    required this.controller,
    required this.hand,
    required this.mode,
    required this.press,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final FlowwTimePickerController controller;
  final Animation<double> hand;
  final Animation<double> mode;
  final Animation<double> press;
  final ValueChanged<double> onDragStart;
  final ValueChanged<double> onDragUpdate;
  final VoidCallback onDragEnd;

  static double angleAt(Offset local, double size) {
    final dx = local.dx - size / 2;
    final dy = local.dy - size / 2;
    return math.atan2(dx, -dy);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, AppTimePicker.dialMaxSize);
        return Center(
          child: SizedBox.square(
            dimension: size,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanDown: (d) => onDragStart(angleAt(d.localPosition, size)),
              onPanUpdate: (d) => onDragUpdate(angleAt(d.localPosition, size)),
              onPanEnd: (_) => onDragEnd(),
              onPanCancel: onDragEnd,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _DialPainter(
                          controller: controller,
                          hand: hand,
                          mode: mode,
                          press: press,
                          colors: context.colors,
                          rim: context.gradients.glassRim,
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: _DialLensLayer(hand: hand, press: press),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DialGeometry {
  const _DialGeometry(this.size);

  final Size size;

  Offset get center => size.center(Offset.zero);
  double get radius => size.shortestSide / 2;
  double get labelRadius => radius - AppTimePicker.dialLabelInset;

  Offset at(double angle, double r) =>
      center + Offset(math.sin(angle) * r, -math.cos(angle) * r);

  static double distance(double a, double b) {
    final turn = math.pi * 2;
    final d = ((a - b) % turn + turn) % turn;
    return math.min(d, turn - d);
  }
}

class _DialLensLayer extends StatefulWidget {
  const _DialLensLayer({required this.hand, required this.press});

  final Animation<double> hand;
  final Animation<double> press;

  @override
  State<_DialLensLayer> createState() => _DialLensLayerState();
}

class _DialLensLayerState extends State<_DialLensLayer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.hand, widget.press]),
        builder: (context, _) {
          final box = this.context.findRenderObject();
          if (box is! RenderBox || !box.hasSize) return const SizedBox.shrink();
          final geometry = _DialGeometry(box.size);
          final lensSize =
              AppTimePicker.dialLensSize *
              (1 + AppTimePicker.dialLensPressGrow * widget.press.value);
          final local = Rect.fromCenter(
            center: geometry.at(widget.hand.value, geometry.labelRadius),
            width: lensSize,
            height: lensSize,
          );
          final topLeft = box.localToGlobal(local.topLeft);
          final bottomRight = box.localToGlobal(local.bottomRight);
          return Stack(
            children: [
              Positioned.fromRect(
                rect: local,
                child: GlassLens(
                  globalRect: Rect.fromPoints(topLeft, bottomRight),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.controller,
    required this.hand,
    required this.mode,
    required this.press,
    required this.colors,
    required this.rim,
  }) : super(repaint: Listenable.merge([controller, hand, mode, press]));

  final FlowwTimePickerController controller;
  final Animation<double> hand;
  final Animation<double> mode;
  final Animation<double> press;
  final AppColorTokens colors;
  final Gradient rim;

  static const int _ticks = 60;
  static const int _majorEvery = 5;
  static const int _hours = 12;
  static const double _tailBase = 0.55;
  static const double _tailPress = 0.65;
  static const double _labelTravel = 0.12;
  static const double _coverReach = 1.6;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _DialGeometry(size);
    final angle = hand.value;
    final pressT = press.value;

    _paintDisc(canvas, g);
    _paintTail(canvas, g, angle, pressT);
    _paintTicks(canvas, g, angle);
    _paintLabels(canvas, g, angle);
    _paintHand(canvas, g, angle);
    _paintDrop(canvas, g, angle);
  }

  void _paintDisc(Canvas canvas, _DialGeometry g) {
    canvas.drawCircle(
      g.center,
      g.radius,
      Paint()
        ..color = colors.textPrimary.withValues(
          alpha: AppTimePicker.dialFillOpacity,
        ),
    );
    canvas.drawCircle(
      g.center,
      g.labelRadius * 0.55,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppTimePicker.dialRimWidth
        ..color = colors.textPrimary.withValues(
          alpha: AppTimePicker.dialRingOpacity,
        ),
    );
    final bounds = Rect.fromCircle(center: g.center, radius: g.radius);
    canvas.drawCircle(
      g.center,
      g.radius - AppTimePicker.dialRimWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppTimePicker.dialRimWidth
        ..shader = rim.createShader(bounds),
    );
  }

  void _paintTail(Canvas canvas, _DialGeometry g, double angle, double pressT) {
    final tail = _tailBase + _tailPress * pressT;
    final r = g.radius - AppTimePicker.dialTickInset / 2;
    final arc = Rect.fromCircle(center: g.center, radius: r);
    canvas.save();
    canvas.translate(g.center.dx, g.center.dy);
    canvas.rotate(angle - math.pi / 2 - tail);
    canvas.translate(-g.center.dx, -g.center.dy);
    final shader = ui.Gradient.sweep(
      g.center,
      [
        colors.primary.withValues(alpha: 0),
        colors.primary.withValues(alpha: AppTimePicker.dialTrailOpacity),
        colors.primary,
      ],
      const [0, 0.7, 1],
      TileMode.clamp,
      0,
      tail,
    );
    canvas.drawArc(
      arc,
      0,
      tail,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = AppTimePicker.dialTrailWidth
        ..shader = shader,
    );
    canvas.restore();
  }

  void _paintTicks(Canvas canvas, _DialGeometry g, double angle) {
    final idle = colors.textPrimary.withValues(
      alpha: AppTimePicker.dialTickIdleOpacity,
    );
    final outer = g.radius - AppTimePicker.dialTickInset;
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < _ticks; i++) {
      final a = i / _ticks * math.pi * 2;
      final major = i % _majorEvery == 0;
      final k = _proximity(a, angle);
      final length =
          (major ? AppTimePicker.dialTickMajor : AppTimePicker.dialTickMinor) +
          AppSizes.s6 * k;
      paint
        ..color = Color.lerp(idle, colors.primary, k)!
        ..strokeWidth = major
            ? AppTimePicker.dialTickMajorWidth
            : AppTimePicker.dialTickWidth;
      canvas.drawLine(g.at(a, outer), g.at(a, outer - length), paint);
    }
  }

  void _paintLabels(Canvas canvas, _DialGeometry g, double angle) {
    final t = mode.value;
    final hourAlpha = (1 - t).clamp(0.0, 1.0);
    final minuteAlpha = t.clamp(0.0, 1.0);
    if (hourAlpha > 0) {
      _paintLabelSet(
        canvas,
        g,
        angle,
        alpha: hourAlpha,
        scale: 1 - AppTimePicker.dialModeLabelShrink * t,
        radius: g.labelRadius * (1 - _labelTravel * t),
        label: (i) => '${i == 0 ? _hours : i}',
      );
    }
    if (minuteAlpha > 0) {
      _paintLabelSet(
        canvas,
        g,
        angle,
        alpha: minuteAlpha,
        scale: 1 + AppTimePicker.dialModeLabelShrink * (1 - t),
        radius: g.labelRadius * (1 + _labelTravel * (1 - t)),
        label: (i) => (i * _majorEvery).toString().padLeft(2, '0'),
      );
    }
  }

  void _paintLabelSet(
    Canvas canvas,
    _DialGeometry g,
    double angle, {
    required double alpha,
    required double scale,
    required double radius,
    required String Function(int) label,
  }) {
    for (var i = 0; i < _hours; i++) {
      final a = i / _hours * math.pi * 2;
      final arcGap = _DialGeometry.distance(a, angle);
      final chord = 2 * g.labelRadius * math.sin(arcGap / 2);
      final cover = (1 - chord / (AppTimePicker.dialDropRadius * _coverReach))
          .clamp(0.0, 1.0);
      final visible = alpha * (1 - cover);
      if (visible <= 0) continue;
      final k = _proximity(a, angle);
      final painter = TextPainter(
        text: TextSpan(
          text: label(i),
          style: AppTypography.bodyLargeMedium.copyWith(
            color: Color.lerp(
              colors.textPrimary,
              colors.primary,
              k,
            )!.withValues(alpha: visible),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final s = scale * (1 + AppTimePicker.dialLabelMagnify * k);
      final p = g.at(a, radius);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.scale(s);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
      painter.dispose();
    }
  }

  void _paintHand(Canvas canvas, _DialGeometry g, double angle) {
    final tip = g.at(angle, g.labelRadius - AppTimePicker.dialDropRadius);
    canvas.drawLine(
      g.center,
      tip,
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = AppTimePicker.dialHandWidth
        ..shader = ui.Gradient.linear(g.center, tip, [
          colors.primary.withValues(alpha: AppTimePicker.dialTrailOpacity),
          colors.primary,
        ]),
    );
    canvas.drawCircle(
      g.center,
      AppTimePicker.dialHubRadius,
      Paint()..color = colors.primary,
    );
  }

  void _paintDrop(Canvas canvas, _DialGeometry g, double angle) {
    final center = g.at(angle, g.labelRadius);
    canvas.drawCircle(
      center,
      AppTimePicker.dialDropRadius,
      Paint()..color = colors.primary,
    );
    final painter = TextPainter(
      text: TextSpan(
        text: controller.isMinute ? controller.minuteText : controller.hourText,
        style: AppTypography.labelLargeSemiBold.copyWith(
          color: colors.backgroundPrimary,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  double _proximity(double a, double angle) {
    final d = _DialGeometry.distance(a, angle);
    final k = (1 - d / AppTimePicker.dialProximitySpan).clamp(0.0, 1.0);
    return Curves.easeOut.transform(k);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.controller != controller ||
      old.colors != colors ||
      old.rim != rim ||
      old.hand != hand ||
      old.mode != mode ||
      old.press != press;
}
