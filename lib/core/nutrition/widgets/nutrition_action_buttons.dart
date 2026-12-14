import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class NutritionActionButtons extends StatelessWidget {
  const NutritionActionButtons({super.key, this.onScanFood, this.onLogFood});

  final VoidCallback? onScanFood;
  final VoidCallback? onLogFood;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primaryAlt;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PillButton(
          onPressed: onScanFood,
          width: AppSizes.s46,
          height: AppSizes.s46,
          child: AppGlyph(AppIcons.foodScan, size: AppIconSizes.md),
        ),
        SizedBox(width: AppSpacing.md),
        PillButton(
          onPressed: onLogFood,
          height: AppSizes.s46,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.xl2,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppGlyph(AppIcons.plus, color: accent, size: AppIconSizes.md),
              SizedBox(width: AppSpacing.xs),
              Text(
                'Log Food',
                style: AppTypography.labelMediumSemiBold.copyWith(
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
