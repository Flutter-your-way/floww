import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/home/services/daily_quote_service.dart';

class DailyQuoteCard extends StatelessWidget {
  const DailyQuoteCard({super.key, required this.quote});

  final DailyQuote quote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl3,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Text(
            quote.text,
            textAlign: TextAlign.center,
            style: AppTypography.labelMediumRegular.copyWith(
              color: colors.textPrimary.withValues(alpha: AppOpacity.mutedIcon),
              fontStyle: FontStyle.italic,
            ),
          ),
          if (quote.author.isNotEmpty)
            Text(
              quote.author,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
