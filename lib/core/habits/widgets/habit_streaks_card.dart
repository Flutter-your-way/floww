import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class HabitStreaksCard extends StatelessWidget {
  const HabitStreaksCard({super.key, required this.items});

  final List<HabitStreakItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'Habit Streaks',
            titleStyle: AppTypography.heading4SemiBold,
          ),
          SizedBox(height: AppSpacing.xl),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: AppSpacing.xl3,
                thickness: AppSizes.s1,
                color: context.colors.borderSubtle,
              ),
            _StreakRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.item});

  final HabitStreakItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: Text(
            item.title,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelLargeSemiBold,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        AppGlyph(AppIcons.streak, size: AppIconSizes.md),
        SizedBox(width: AppSpacing.xs),
        Text(
          item.daysLabel,
          style: AppTypography.bodyLargeSemiBoldTight.copyWith(
            color: colors.accentOrange,
          ),
        ),
        SizedBox(width: AppSpacing.xs),
        Text(
          'days',
          style: AppTypography.bodySmallMediumTight.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
