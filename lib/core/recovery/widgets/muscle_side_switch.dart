import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/effects/inner_glow.dart';
import 'package:floww/config/widgets/effects/liquid_glass.dart';
import 'package:floww/core/recovery/models/muscle_body_side.dart';

class MuscleSideSwitch extends StatelessWidget {
  const MuscleSideSwitch({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final MuscleBodySide selected;
  final ValueChanged<MuscleBodySide> onSelected;

  static const double _segmentWidth = AppSizes.s120;
  static const double _height = AppSizes.s48;
  static const double _inset = AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const sides = MuscleBodySide.values;

    return SizedBox(
      width: _segmentWidth * sides.length + _inset * 2,
      height: _height,
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(AppRadius.full),
        blurSigma: AppGlass.blurSigmaLight,
        thickness: AppGlass.edgeThicknessTight,
        shadows: [
          BoxShadow(
            color: colors.backgroundPrimary.withValues(
              alpha: AppGlass.shadowOpacity,
            ),
            blurRadius: AppGlass.shadowBlur,
            offset: const Offset(0, AppGlass.shadowOffset),
          ),
        ],
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: _inset, vertical: _inset),
          child: Stack(
            children: [
              RepaintBoundary(
                child: _SideThumb(
                  position: sides.indexOf(selected) / (sides.length - 1),
                  width: _segmentWidth,
                ),
              ),
              Row(
                children: [
                  for (final side in sides)
                    Expanded(
                      child: _SideSegment(
                        side: side,
                        isSelected: side == selected,
                        onTap: () => onSelected(side),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideThumb extends StatelessWidget {
  const _SideThumb({required this.position, required this.width});

  final double position;
  final double width;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: position),
      duration: AppGlass.indicatorTravel,
      curve: AppMotion.sideThumbCurve,
      child: const _ThumbGlass(),
      builder: (context, value, child) {
        final stretch = 1 + AppGlass.indicatorStretch * 4 * value * (1 - value);
        return Align(
          alignment: Alignment(value * 2 - 1, 0),
          child: SizedBox(
            width: width,
            height: double.infinity,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(stretch, 2 - stretch, 1),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _ThumbGlass extends StatelessWidget {
  const _ThumbGlass();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.full);

    return DecoratedBox(
      decoration: AppShapes.decoration(
        gradient: context.gradients.glassIndicator,
        borderRadius: radius,
        side: BorderSide(
          color: colors.textPrimary.withValues(
            alpha: AppGlass.indicatorRimOpacity,
          ),
          width: AppSizes.s1,
        ),
        shadows: [
          BoxShadow(
            color: colors.primary.withValues(
              alpha: AppGlass.indicatorGlowOpacity,
            ),
            blurRadius: AppGlass.indicatorGlowBlur,
          ),
        ],
      ),
      child: InnerGlow(
        color: colors.textPrimary.withValues(alpha: AppGlass.innerGlowOpacity),
        radius: AppSizes.s20,
      ),
    );
  }
}

class _SideSegment extends StatelessWidget {
  const _SideSegment({
    required this.side,
    required this.isSelected,
    required this.onTap,
  });

  final MuscleBodySide side;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: AppGlass.indicatorTravel,
          curve: AppMotion.expandCurve,
          style: AppTypography.bodyLargeSemiBold.copyWith(
            color: isSelected ? colors.primary : colors.textSecondary,
          ),
          child: Text(side.label),
        ),
      ),
    );
  }
}
