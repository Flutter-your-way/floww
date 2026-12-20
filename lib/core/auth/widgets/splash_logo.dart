import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/auth/widgets/splash_mark.dart';

class SplashLogo extends StatefulWidget {
  const SplashLogo({super.key, required this.entrance});

  final Animation<double> entrance;

  @override
  State<SplashLogo> createState() => _SplashLogoState();
}

class _SplashLogoState extends State<SplashLogo> {
  ui.Image? _glow;
  Color? _glowColor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final color = context.colors.primary;
    if (color == _glowColor) return;
    _glow?.dispose();
    _glow = SplashMark.renderGlow(color);
    _glowColor = color;
  }

  @override
  void dispose() {
    _glow?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: SplashMark.sizeFor(AppSizes.s96),
        painter: _SplashLogoPainter(
          entrance: widget.entrance,
          fill: context.gradients.full,
          glow: _glow!,
        ),
      ),
    );
  }
}

class _SplashLogoPainter extends CustomPainter {
  _SplashLogoPainter({
    required this.entrance,
    required this.fill,
    required this.glow,
  }) : super(repaint: entrance);

  final Animation<double> entrance;
  final Gradient fill;
  final ui.Image glow;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = entrance.value;
    final opacity = AppMotion.splashMarkFade.transform(progress);
    if (opacity <= 0) return;
    final scale =
        SplashMark.unitScale(size.height) *
        ui.lerpDouble(
          AppMotion.splashMarkStartScale,
          1,
          AppMotion.splashMarkGrow.transform(progress),
        )!;
    final middle = size.center(Offset.zero);
    final center = SplashMark.bounds.center;
    canvas
      ..translate(middle.dx, middle.dy)
      ..scale(scale)
      ..translate(-center.dx, -center.dy);
    SplashMark.paintGlow(
      canvas,
      glow,
      AppMotion.splashGlowIn.transform(progress),
    );
    canvas.drawPath(
      SplashMark.path,
      Paint()
        ..shader = fill.createShader(SplashMark.bounds)
        ..color = Color.fromRGBO(0, 0, 0, opacity),
    );
  }

  @override
  bool shouldRepaint(_SplashLogoPainter oldDelegate) =>
      oldDelegate.entrance != entrance ||
      oldDelegate.fill != fill ||
      oldDelegate.glow != glow;
}
