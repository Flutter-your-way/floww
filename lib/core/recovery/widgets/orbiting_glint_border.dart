import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';

class OrbitingGlintBorder extends StatefulWidget {
  const OrbitingGlintBorder({super.key, this.radius = AppRadius.xl});

  final double radius;

  @override
  State<OrbitingGlintBorder> createState() => _OrbitingGlintBorderState();
}

class _OrbitingGlintBorderState extends State<OrbitingGlintBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbit = AnimationController(
    vsync: this,
    duration: AppMotion.anatomySpinTurn,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _orbit.stop();
    } else if (!_orbit.isAnimating) {
      _orbit.repeat();
    }
  }

  @override
  void dispose() {
    _orbit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _OrbitingGlintPainter(
            orbit: _orbit,
            gradients: context.gradients,
            base: context.colors.borderSubtle,
            glint: context.colors.textPrimary,
            radius: widget.radius,
          ),
        ),
      ),
    );
  }
}

class _OrbitingGlintPainter extends CustomPainter {
  _OrbitingGlintPainter({
    required this.orbit,
    required this.gradients,
    required this.base,
    required this.glint,
    required this.radius,
  }) : super(repaint: orbit);

  static const double _restAngle = -math.pi / 4;
  static const double _glowWidth = AppSizes.s3;
  static const double _glowSigma = AppSizes.s4;

  final Animation<double> orbit;
  final AppGradientTokens gradients;
  final Color base;
  final Color glint;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final outline = AppShapes.border(
      borderRadius: BorderRadius.circular(radius),
    ).getOuterPath(bounds.deflate(AppSizes.s1 / 2));
    final shader = gradients
        .glintSweep(glint, _restAngle + orbit.value * 2 * math.pi)
        .createShader(bounds);

    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.s1
        ..color = base,
    );
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _glowWidth
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _glowSigma)
        ..shader = shader,
    );
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.s1
        ..shader = shader,
    );
  }

  @override
  bool shouldRepaint(_OrbitingGlintPainter oldDelegate) =>
      oldDelegate.orbit != orbit ||
      oldDelegate.gradients != gradients ||
      oldDelegate.base != base ||
      oldDelegate.glint != glint ||
      oldDelegate.radius != radius;
}
