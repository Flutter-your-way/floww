import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class FoodLogMainCircle extends StatelessWidget {
  const FoodLogMainCircle({
    super.key,
    required this.openness,
    required this.isOpen,
    this.onPressed,
  });

  static const String openLabel = 'Log Food';
  static const String closeLabel = 'Close';
  static const double size = AppSizes.s56;
  static const double _badgeSize = AppSizes.s20;
  static const double _badgeOverhang = AppSizes.s2;

  final Animation<double> openness;
  final bool isOpen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final closed = ReverseAnimation(openness);

    return Semantics(
      container: true,
      button: true,
      label: isOpen ? closeLabel : openLabel,
      excludeSemantics: true,
      onTap: onPressed,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: colors.backgroundPrimary.withValues(
                alpha: AppGlass.shadowOpacity,
              ),
              blurRadius: AppGlass.shadowBlur,
              offset: const Offset(0, AppGlass.shadowOffset),
            ),
            BoxShadow(
              color: colors.primary.withValues(
                alpha: AppOpacity.buttonGlowStrong,
              ),
              blurRadius: AppSizes.s20,
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PillButton(
              width: size,
              height: size,
              onPressed: onPressed,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ScaleTransition(
                    scale: closed,
                    child: const AppGlyph(AppIcons.foodLog, size: AppSizes.s44),
                  ),
                  ScaleTransition(
                    scale: openness,
                    child: RotationTransition(
                      turns: openness.drive(
                        Tween(begin: -AppMotion.foodMenuTurns, end: 0),
                      ),
                      child: AppGlyph(
                        AppIcons.close,
                        tone: colors.primaryAlt,
                        size: AppIconSizes.lg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: -_badgeOverhang,
              bottom: -_badgeOverhang,
              child: IgnorePointer(
                child: ScaleTransition(
                  scale: closed,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.primaryAlt,
                      border: Border.all(
                        color: colors.backgroundPrimary,
                        width: AppSizes.s2,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      ),
                    ),
                    child: SizedBox.square(
                      dimension: _badgeSize,
                      child: Center(
                        child: AppGlyph(
                          AppIcons.plus,
                          color: colors.backgroundPrimary,
                          size: AppIconSizes.xs,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
