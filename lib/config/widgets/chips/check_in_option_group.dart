import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';

class CheckInOptionGroup<T> extends StatelessWidget {
  const CheckInOptionGroup({
    super.key,
    required this.title,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.isSelected,
    this.perRow,
  });

  final String title;
  final List<T> options;
  final String Function(T option) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;
  final bool Function(T option)? isSelected;
  final int? perRow;

  bool _picked(T option) => isSelected?.call(option) ?? option == selected;

  @override
  Widget build(BuildContext context) {
    final perRow = this.perRow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: AppTypography.bodyMediumMedium.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        if (perRow == null)
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final option in options)
                _OptionPill(
                  label: labelOf(option),
                  picked: _picked(option),
                  height: AppSizes.s36,
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  onPressed: () => onSelected(option),
                ),
            ],
          )
        else
          for (var start = 0; start < options.length; start += perRow) ...[
            if (start > 0) SizedBox(height: AppSpacing.md),
            Row(
              children: [
                for (var i = start; i < start + perRow; i++) ...[
                  if (i > start) SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: i < options.length
                        ? _OptionPill(
                            label: labelOf(options[i]),
                            picked: _picked(options[i]),
                            height: AppSizes.s40,
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            onPressed: () => onSelected(options[i]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ],
      ],
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.label,
    required this.picked,
    required this.height,
    required this.padding,
    required this.onPressed,
  });

  final String label;
  final bool picked;
  final double height;
  final EdgeInsetsGeometry padding;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PillButton(
      variant: picked ? PillButtonVariant.accent : PillButtonVariant.glass,
      height: height,
      padding: padding,
      label: label,
      labelStyle: AppTypography.bodySmallSemiBold,
      labelColor: picked ? null : context.colors.textSecondary,
      onPressed: onPressed,
    );
  }
}
