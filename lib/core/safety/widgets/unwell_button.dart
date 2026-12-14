import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class UnwellButton extends StatelessWidget {
  const UnwellButton({super.key, required this.onPressed});

  static const String label = 'I feel unwell';

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: onPressed,
      child: Container(
        height: AppSizes.s36,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: AppShapes.decoration(
          color: colors.destructiveTint,
          borderRadius: BorderRadius.circular(AppRadius.full),
          side: BorderSide(
            color: colors.destructiveOutline,
            width: AppSizes.s1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppGlyph(
              AppIcons.heartRate,
              size: AppIconSizes.xs,
              color: colors.destructiveBorder,
              monochrome: true,
            ),
            SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: AppTypography.labelMediumSemiBold.copyWith(
                color: colors.destructiveBorder,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
