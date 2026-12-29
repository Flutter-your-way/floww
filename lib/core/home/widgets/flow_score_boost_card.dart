import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class FlowScoreBoostCard extends StatelessWidget {
  const FlowScoreBoostCard({super.key, required this.boosts, this.onBoostTap});

  final List<FlowScoreBoost> boosts;
  final ValueChanged<FlowScoreBoost>? onBoostTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.highlighted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppGlyph(
                AppIcons.bolt,
                color: context.colors.primary,
                monochrome: true,
                size: AppIconSizes.md,
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'How to Increase Your FLOWW Score',
                    maxLines: 1,
                    softWrap: false,
                    style: context.textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < boosts.length; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Divider(height: 1, color: context.colors.borderSubtle),
              ),
            _BoostRow(
              boost: boosts[i],
              onTap: onBoostTap == null ? null : () => onBoostTap!(boosts[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _BoostRow extends StatelessWidget {
  const _BoostRow({required this.boost, this.onTap});

  final FlowScoreBoost boost;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Row(
        children: [
          AppGlyph(
            boost.completed ? AppIcons.habits : AppIcons.unchecked,
            color: boost.completed
                ? context.colors.primary
                : context.colors.borderMedium,
            size: AppIconSizes.lg,
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Text(
              boost.label,
              style: context.textTheme.bodyLarge?.copyWith(
                color: boost.completed ? context.colors.textSecondary : null,
                decoration: boost.completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: AppShapes.decoration(
              color: context.colors.tint,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              '+${boost.points} points',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
