import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/nutrition/models/macro_nutrient.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/widgets/macro_split_bar.dart';
import 'package:floww/core/nutrition/widgets/nutrition_colors.dart';

class MacroSplitLabels extends StatelessWidget {
  const MacroSplitLabels({super.key, required this.shares});

  final List<MacroShare> shares;

  MacroShare _shareOf(MacroNutrient macro) =>
      shares.firstWhere((item) => item.macro == macro);

  @override
  Widget build(BuildContext context) {
    final protein = _shareOf(MacroNutrient.protein);
    final carbs = _shareOf(MacroNutrient.carbs);
    final fats = _shareOf(MacroNutrient.fats);

    if (shares.every((item) => item.share <= 0)) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [for (final item in shares) _MacroSplitLabel(share: item)],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return _LabelAtOffset(
          offset: fats.share > 0
              ? MacroSplitBar.startOf(MacroNutrient.fats, shares, width)
              : width,
          leading: _LabelAtOffset(
            offset: MacroSplitBar.startOf(MacroNutrient.carbs, shares, width),
            leading: _MacroSplitLabel(share: protein),
            label: _MacroSplitLabel(share: carbs),
          ),
          label: _MacroSplitLabel(share: fats),
        );
      },
    );
  }
}

class _LabelAtOffset extends StatelessWidget {
  const _LabelAtOffset({
    required this.offset,
    required this.leading,
    required this.label,
  });

  final double offset;
  final Widget leading;
  final Widget label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: offset),
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: leading,
            ),
          ),
        ),
        label,
      ],
    );
  }
}

class _MacroSplitLabel extends StatelessWidget {
  const _MacroSplitLabel({required this.share});

  final MacroShare share;

  @override
  Widget build(BuildContext context) {
    return Text(
      '${share.macro.label} ${share.shareLabel}',
      style: context.textTheme.labelSmall?.copyWith(
        color: share.macro.colorOf(context),
      ),
    );
  }
}
