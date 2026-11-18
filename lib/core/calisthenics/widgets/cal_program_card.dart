import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';

class CalProgramCard extends StatelessWidget {
  const CalProgramCard({super.key, required this.program});

  final CalProgramCardItem program;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      borderColor: program.isCurrent ? colors.primary : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            program.isCurrent
                ? '${program.title} · your program'
                : program.isAddOn
                ? '${program.title} · add-on'
                : program.title,
            style: AppTypography.bodyLargeSemiBoldTight.copyWith(
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.xxs),
          Text(
            program.tagline,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            program.meta,
            style: AppTypography.captionSemiBold.copyWith(
              color: colors.textTertiary,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Entry: ${program.entry}',
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.xxs),
          Text(
            'Exit: ${program.exit}',
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
