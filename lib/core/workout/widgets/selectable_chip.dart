import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class SelectableChip extends StatelessWidget {
  const SelectableChip({
    super.key,
    required this.label,
    required this.isSelected,
    this.trailingIcon,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final IconData? trailingIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final trailingIcon = this.trailingIcon;
    final foreground = isSelected ? colors.primaryAlt : colors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        decoration: AppShapes.decoration(
          color: isSelected ? colors.bgTinted : colors.backgroundSurface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          side: isSelected
              ? BorderSide(color: colors.primary, width: AppSizes.s1)
              : BorderSide.none,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: context.textTheme.bodyMedium?.copyWith(
                color: foreground,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            if (trailingIcon != null) ...[
              SizedBox(width: AppSpacing.xs),
              AppGlyph(
                trailingIcon,
                size: AppIconSizes.sm,
                color: foreground,
                monochrome: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
