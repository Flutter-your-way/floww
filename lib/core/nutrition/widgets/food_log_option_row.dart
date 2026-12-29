import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/nutrition/models/food_log_method.dart';

class FoodLogOptionRow extends StatelessWidget {
  const FoodLogOptionRow({
    super.key,
    required this.method,
    required this.stretch,
    this.onTap,
  });

  static const double height = AppSizes.s44;
  static const double _discInset = AppSizes.s4;
  static const double _discSize = height - _discInset * 2;
  static const Interval _textFade = Interval(0.45, 1);

  final FoodLogMethod method;
  final Animation<double> stretch;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gradients = context.gradients;
    final blend = switch (method) {
      FoodLogMethod.scan => [
        gradients.hydrationFill.colors.first,
        gradients.tealFill.colors[1],
      ],
      FoodLogMethod.describe => [
        gradients.violetFill.colors.first,
        gradients.magentaFill.colors[1],
      ],
      FoodLogMethod.create => [
        gradients.caloriesFill.colors.first,
        gradients.fatsFill.colors[1],
      ],
    };

    return Semantics(
      container: true,
      button: true,
      label: '${method.label}. ${method.caption}',
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        onTap: onTap,
        child: CustomPaint(
          painter: _CapsulePainter(
            stretch: stretch,
            fill: Color.alphaBlend(
              blend.first.withValues(alpha: AppOpacity.tintFill),
              colors.backgroundElevated,
            ),
            rim: colors.borderMedium,
            shadow: colors.backgroundPrimary.withValues(
              alpha: AppGlass.shadowOpacity,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.xl,
                right: _discInset,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRect(
                      clipper: _LabelClipper(stretch),
                      child: FadeTransition(
                        opacity: stretch.drive(
                          Animatable.fromCallback(
                            (value) =>
                                _textFade.transform(value.clamp(0.0, 1.0)),
                          ),
                        ),
                        child: Text(
                          method.label,
                          style: AppTypography.bodyMediumSemiBold.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Container(
                    width: _discSize,
                    height: _discSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: blend,
                      ),
                    ),
                    child: RotationTransition(
                      turns: stretch.drive(
                        Tween(begin: -AppMotion.foodMenuTurns, end: 0),
                      ),
                      child: AppGlyph(
                        method.icon,
                        tone: colors.textPrimary,
                        size: AppIconSizes.md,
                        glow: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LabelClipper extends CustomClipper<Rect> {
  _LabelClipper(this.stretch) : super(reclip: stretch);

  final Animation<double> stretch;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    size.width * (1 - stretch.value.clamp(0.0, 1.0)),
    0,
    size.width,
    size.height,
  );

  @override
  bool shouldReclip(_LabelClipper oldClipper) => oldClipper.stretch != stretch;
}

class _CapsulePainter extends CustomPainter {
  _CapsulePainter({
    required this.stretch,
    required this.fill,
    required this.rim,
    required this.shadow,
  }) : super(repaint: stretch);

  final Animation<double> stretch;
  final Color fill;
  final Color rim;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final width = ui.lerpDouble(size.height, size.width, stretch.value)!;
    final capsule = RRect.fromLTRBR(
      size.width - width,
      0,
      size.width,
      size.height,
      Radius.circular(size.height / 2),
    );
    canvas
      ..drawRRect(
        capsule.shift(const Offset(0, AppSizes.s4)),
        Paint()
          ..color = shadow
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            Shadow.convertRadiusToSigma(AppSizes.s12),
          ),
      )
      ..drawRRect(capsule, Paint()..color = fill)
      ..drawRRect(
        capsule.deflate(AppSizes.s1 / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.s1
          ..color = rim,
      );
  }

  @override
  bool shouldRepaint(_CapsulePainter oldDelegate) =>
      oldDelegate.stretch != stretch ||
      oldDelegate.fill != fill ||
      oldDelegate.rim != rim ||
      oldDelegate.shadow != shadow;
}
