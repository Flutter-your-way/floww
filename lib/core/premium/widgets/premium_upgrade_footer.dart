import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/core/premium/widgets/premium_store_links.dart';

class PremiumUpgradeFooter extends StatelessWidget {
  const PremiumUpgradeFooter({
    super.key,
    required this.label,
    required this.footnote,
    required this.isLoading,
    required this.onPressed,
    required this.links,
    this.skipLabel,
    this.onSkip,
  });

  final String label;
  final String footnote;
  final bool isLoading;
  final VoidCallback? onPressed;
  final List<PremiumStoreLink> links;
  final String? skipLabel;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final skipLabel = this.skipLabel;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PillButton(
          variant: PillButtonVariant.primary,
          isLoading: isLoading,
          onPressed: onPressed,
          child: AnimatedValueText(
            value: label,
            alignment: Alignment.center,
            textAlign: TextAlign.center,
            style: AppTypography.heading4SemiBold.copyWith(
              color: context.colors.backgroundSecondary,
            ),
          ),
        ),
        if (skipLabel != null) ...[
          SizedBox(height: AppSpacing.lg),
          Center(
            child: PressScale(
              onTap: onSkip,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  skipLabel,
                  style: AppTypography.labelLargeMedium.copyWith(
                    color: context.colors.textSubtle,
                  ),
                ),
              ),
            ),
          ),
        ],
        SizedBox(height: AppSpacing.lg),
        Text(
          footnote,
          textAlign: TextAlign.center,
          style: AppTypography.bodySmallRegularTight.copyWith(
            color: context.colors.textSubtle,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        PremiumStoreLinks(links: links),
      ],
    );
  }
}
