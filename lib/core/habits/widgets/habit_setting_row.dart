import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class HabitSettingRow extends StatelessWidget {
  const HabitSettingRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      child: PressScale(
        haptic: true,
        onTap: onPressed,
        child: SizedBox(
          height: AppSizes.s48,
          child: Row(
            children: [
              AppGlyph(icon, size: AppIconSizes.md, glow: false),
              const SizedBox(width: AppSpacing.md),
              Text(
                label,
                style: AppTypography.bodyMediumMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMediumMedium.copyWith(
                    color: colors.textSubtle,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppGlyph(
                AppIcons.chevronRight,
                size: AppIconSizes.sm,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
