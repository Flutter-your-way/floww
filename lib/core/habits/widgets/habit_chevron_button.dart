import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class HabitChevronButton extends StatelessWidget {
  const HabitChevronButton({
    super.key,
    required this.label,
    this.onPressed,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      haptic: true,
      onTap: onPressed,
      child: Container(
        height: AppSizes.s32,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: AppShapes.decoration(
          color: backgroundColor ?? colors.backgroundElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: AppTypography.bodyMediumMedium),
            SizedBox(width: AppSpacing.xs),
            AppGlyph(
              AppIcons.chevronDown,
              size: AppIconSizes.sm,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
