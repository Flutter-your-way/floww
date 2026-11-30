import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';

class AppChipTabs<T> extends StatelessWidget {
  const AppChipTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.isExpanded = true,
  });

  final List<T> items;
  final T selected;
  final String Function(T item) labelOf;
  final ValueChanged<T> onSelected;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: AppSpacing.md),
          if (isExpanded)
            Expanded(
              child: _Chip(
                label: labelOf(items[i]),
                isSelected: items[i] == selected,
                onTap: () => onSelected(items[i]),
              ),
            )
          else
            _Chip(
              label: labelOf(items[i]),
              isSelected: items[i] == selected,
              onTap: () => onSelected(items[i]),
            ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  void _select() {
    if (!isSelected) HapticManager.selection();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: _select,
      child: AnimatedContainer(
        duration: AppMotion.expand,
        curve: AppMotion.expandCurve,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: AppShapes.decoration(
          color: isSelected ? colors.tint : colors.backgroundPrimary,
          borderRadius: BorderRadius.circular(AppRadius.full),
          side: BorderSide(
            color: isSelected ? colors.primary : colors.backgroundSecondary,
            width: AppSizes.hairline,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: isSelected
                ? context.textTheme.labelMedium?.copyWith(color: colors.primary)
                : context.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
          ),
        ),
      ),
    );
  }
}
