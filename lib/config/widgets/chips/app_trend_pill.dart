import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class AppTrendPill extends StatelessWidget {
  const AppTrendPill({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: AppShapes.decoration(
        color: colors.backgroundSurface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: AppMotion.expand,
            child: AppGlyph(
              icon,
              key: ValueKey(icon),
              size: AppIconSizes.sm,
              color: color,
            ),
          ),
          SizedBox(width: AppSpacing.xs),
          Flexible(
            child: AnimatedSize(
              duration: AppMotion.expand,
              curve: AppMotion.expandCurve,
              alignment: Alignment.centerLeft,
              child: AnimatedValueText(
                value: label,
                style: AppTypography.bodySmallBoldTight.copyWith(color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
