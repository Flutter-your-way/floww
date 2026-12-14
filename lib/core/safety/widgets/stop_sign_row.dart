import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class StopSignRow extends StatelessWidget {
  const StopSignRow({
    super.key,
    required this.label,
    required this.onTap,
    this.isMuted = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = isMuted ? colors.textSubtle : colors.textPrimary;

    return PressScale(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            AppGlyph(
              isMuted ? AppIcons.check : AppIcons.heartRate,
              size: AppIconSizes.sm,
              color: isMuted ? colors.textMuted : colors.destructiveBorder,
              monochrome: true,
            ),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMediumMedium.copyWith(color: color),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            AppGlyph(
              AppIcons.chevronRight,
              size: AppIconSizes.sm,
              color: colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class StopSignDivider extends StatelessWidget {
  const StopSignDivider({super.key});

  @override
  Widget build(BuildContext context) => Divider(
    height: AppSpacing.xs,
    thickness: AppSizes.s1,
    color: context.colors.borderSubtle,
  );
}
