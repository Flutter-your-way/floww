import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WorkoutMetaPill extends StatelessWidget {
  const WorkoutMetaPill({
    super.key,
    required this.label,
    this.icon,
    this.leading,
    this.color,
  });

  final String label;
  final IconData? icon;
  final Widget? leading;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = this.icon;
    final leading = this.leading;
    final foreground = color ?? colors.textPrimary;

    return Container(
      height: AppSizes.s28,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: AppShapes.decoration(
        color: colors.scrim,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading,
            SizedBox(width: AppSpacing.xs),
          ] else if (icon != null) ...[
            AppGlyph(icon, size: AppIconSizes.sm, color: colors.primary),
            SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmallSemiBold.copyWith(
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
