import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/premium/widgets/premium_crown_medallion.dart';

class PremiumStatusCard extends StatelessWidget {
  const PremiumStatusCard({
    super.key,
    required this.title,
    required this.message,
    this.detailLabel,
    this.detailValue,
    this.actionLabel,
    this.onAction,
  });

  final String? detailLabel;
  final String? detailValue;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final actionLabel = this.actionLabel;
    final detailLabel = this.detailLabel;
    final detailValue = this.detailValue;

    return AppCard(
      variant: AppCardVariant.glow,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl2,
        vertical: AppSpacing.xl2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StatusHeader(title: title, message: message),
          if (detailLabel != null && detailValue != null) ...[
            Divider(
              height: AppSpacing.xl4,
              thickness: AppSizes.s1,
              color: context.colors.borderSubtle,
            ),
            _StatusDetailRow(label: detailLabel, value: detailValue),
          ],
          if (actionLabel != null) ...[
            SizedBox(height: AppSpacing.xl2),
            PillButton(
              variant: PillButtonVariant.primary,
              label: actionLabel,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const PremiumCrownMedallion(
          size: AppSizes.s56,
          iconSize: AppIconSizes.md,
        ),
        SizedBox(width: AppSpacing.xl),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.heading3SmallBold),
              SizedBox(height: AppSpacing.xs),
              Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmallMedium.copyWith(
                  color: context.colors.textSubtle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusDetailRow extends StatelessWidget {
  const _StatusDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        const AppGlyph(AppIcons.calendar, size: AppIconSizes.xs, glow: false),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmallMedium.copyWith(
              color: colors.textSubtle,
            ),
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Text(
          value,
          style: AppTypography.bodySmallSemiBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
