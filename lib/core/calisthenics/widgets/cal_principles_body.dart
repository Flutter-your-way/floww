import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_bullet_card.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/calisthenics/data/cal_principles_copy.dart';
import 'package:floww/core/calisthenics/models/cal_principle_item.dart';
import 'package:floww/config/constants/app_icons.dart';

class CalPrinciplesBody extends StatelessWidget {
  const CalPrinciplesBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CalPrincipleList(items: CalPrinciplesCopy.principles),
        SizedBox(height: AppSpacing.lg),
        const AppBulletCard(
          title: CalPrinciplesCopy.stopRulesHeading,
          icon: AppIcons.shield,
          items: CalPrinciplesCopy.stopRules,
          footnote: CalPrinciplesCopy.disclaimer,
        ),
      ],
    );
  }
}

class CalPrincipleList extends StatelessWidget {
  const CalPrincipleList({super.key, required this.items});

  final List<CalPrincipleItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(
            title: CalPrinciplesCopy.principlesHeading,
            icon: AppIcons.bolt,
            iconColor: context.colors.primary,
          ),
          SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(height: AppSpacing.md),
            _CalPrincipleRow(index: i + 1, item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _CalPrincipleRow extends StatelessWidget {
  const _CalPrincipleRow({required this.index, required this.item});

  final int index;
  final CalPrincipleItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: AppSpacing.xl3,
          child: Text(
            '$index',
            style: AppTypography.bodyMediumSemiBold.copyWith(
              color: colors.primary,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: AppTypography.bodyMediumSemiBold),
              Text(
                item.line,
                style: AppTypography.bodySmallMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
