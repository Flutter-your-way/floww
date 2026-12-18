import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/layout/balanced_rows.dart';
import 'package:floww/config/widgets/buttons/select_buttons/custom_select_button.dart';

class OnboardingPillGrid extends StatelessWidget {
  const OnboardingPillGrid({
    super.key,
    required this.options,
    required this.selected,
    required this.onTap,
    this.removable = const [],
    this.onRemove,
  });

  final List<String> options;
  final List<String> selected;
  final ValueChanged<String> onTap;
  final List<String> removable;
  final ValueChanged<String>? onRemove;

  static const double _gap = AppSpacing.lg;
  static const double _padding = AppSpacing.lg;
  static const double _flexScale = 1000;

  double _naturalWidth(String text, TextScaler scaler, bool removable) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: CustomSelectButton.textStyle),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble() +
        (_padding + CustomSelectButton.borderWidth) * 2 +
        (removable ? AppIconSizes.xs + AppSpacing.sm : 0);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final items = [...options, ...removable];
    final onRemove = this.onRemove;
    return LayoutBuilder(
      builder: (context, constraints) {
        final natural = [
          for (var i = 0; i < items.length; i++)
            _naturalWidth(items[i], scaler, i >= options.length),
        ];
        var next = 0;
        final rows = [
          for (final row in BalancedRows.layout(
            natural,
            constraints.maxWidth,
            _gap,
          ))
            [for (final width in row) (next++, width)],
        ];
        return Column(
          spacing: _gap,
          children: [
            for (final row in rows)
              Row(
                spacing: _gap,
                children: [
                  for (final (index, width) in row)
                    if (index >= options.length)
                      _PillCell(
                        key: ValueKey(items[index]),
                        flex: (width * _flexScale).round(),
                        option: items[index],
                        isSelected: true,
                        trailingIcon: AppIcons.close,
                        onTap: (entry) => onRemove?.call(entry),
                      )
                    else
                      _PillCell(
                        flex: (width * _flexScale).round(),
                        option: items[index],
                        isSelected: selected.contains(items[index]),
                        onTap: onTap,
                      ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _PillCell extends StatelessWidget {
  const _PillCell({
    super.key,
    required this.flex,
    required this.option,
    required this.isSelected,
    required this.onTap,
    this.trailingIcon,
  });

  final int flex;
  final String option;
  final bool isSelected;
  final ValueChanged<String> onTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: CustomSelectButton(
        text: option,
        isSelected: isSelected,
        width: double.infinity,
        horizontalPadding: OnboardingPillGrid._padding,
        trailingIcon: trailingIcon,
        onTap: () => onTap(option),
      ),
    );
  }
}
