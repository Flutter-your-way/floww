import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/core/nutrition/widgets/nutrition_colors.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class MacronutrientsCard extends StatelessWidget {
  const MacronutrientsCard({
    super.key,
    required this.items,
    this.onLearnMore,
    this.onQuickLog,
  });

  final List<MacroProgressItem> items;
  final VoidCallback? onLearnMore;
  final void Function(MacroProgressItem item)? onQuickLog;

  static const _columns = 3;

  @override
  Widget build(BuildContext context) {
    final onQuickLog = this.onQuickLog;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(
            title: 'Macronutrients',
            onTap: onLearnMore,
            trailing: Text(
              'Learn More',
              style: context.textTheme.labelMedium?.copyWith(
                color: context.colors.primary,
                decoration: TextDecoration.underline,
                decorationColor: context.colors.primary,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          for (var row = 0; row < items.length; row += _columns) ...[
            if (row > 0) SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                for (
                  var i = row;
                  i < row + _columns && i < items.length;
                  i++
                ) ...[
                  if (i > row) SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: PressScale(
                      haptic: true,
                      onTap: onQuickLog == null
                          ? onLearnMore
                          : () => onQuickLog(items[i]),
                      child: _MacroColumn(item: items[i]),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MacroColumn extends StatelessWidget {
  const _MacroColumn({required this.item});

  final MacroProgressItem item;

  @override
  Widget build(BuildContext context) {
    final captionStyle = context.textTheme.bodySmall?.copyWith(
      color: context.colors.textSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppGlyph(
              item.icon,
              size: AppIconSizes.xs,
              color: item.tone.fillOf(context).colors.first,
            ),
            SizedBox(width: AppSpacing.xs),
            Text(item.label, style: captionStyle),
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              item.amountLabel,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: item.isOverLimit
                    ? context.colors.destructiveBorder
                    : null,
              ),
            ),
            Expanded(
              child: Text(
                item.goalLabel,
                overflow: TextOverflow.ellipsis,
                style: captionStyle,
              ),
            ),
            Text(item.percentLabel, style: captionStyle),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        AppProgressBar(
          progress: item.progress,
          gradient: item.isOverLimit
              ? nutrientLimitFill(context)
              : item.tone.fillOf(context),
          animated: true,
        ),
      ],
    );
  }
}
