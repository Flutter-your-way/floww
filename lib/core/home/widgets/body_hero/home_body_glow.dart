import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_layout.dart';

class HomeBodyGlow extends StatelessWidget {
  const HomeBodyGlow({super.key, required this.layout});

  final HomeBodyLayout layout;

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;

    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _HaloPainter(layout: layout, color: primary),
      ),
    );
  }
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter({required this.layout, required this.color});

  static const Size _pool = Size(AppSizes.s240, AppSizes.s72);

  final HomeBodyLayout layout;
  final Color color;

  void _oval(Canvas canvas, Offset center, Size size, double opacity) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(size.width / 2, size.height / 2)
      ..drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = AppGradientTokens.softHalo(
            color,
            opacity,
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
      )
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    _oval(canvas, layout.floor, _pool, AppOpacity.buttonGlowStrong);
  }

  @override
  bool shouldRepaint(_HaloPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.layout.width != layout.width;
}
