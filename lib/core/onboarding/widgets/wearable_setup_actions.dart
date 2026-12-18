import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_outlined_button.dart';

class WearableSetupActions extends StatelessWidget {
  const WearableSetupActions({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.isPrimaryLoading = false,
    this.isPrimaryDisabled = false,
    this.checkAgainLabel,
    this.isChecking = false,
    this.onCheckAgain,
    this.skipLabel,
    this.onSkip,
    this.errorMessage,
  });

  final String primaryLabel;
  final VoidCallback onPrimary;
  final bool isPrimaryLoading;
  final bool isPrimaryDisabled;
  final String? checkAgainLabel;
  final bool isChecking;
  final VoidCallback? onCheckAgain;
  final String? skipLabel;
  final VoidCallback? onSkip;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final errorMessage = this.errorMessage;
    final checkAgainLabel = this.checkAgainLabel;
    final skipLabel = this.skipLabel;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorMessage != null) ...[
          Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.destructive,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Row(
          children: [
            if (checkAgainLabel != null) ...[
              Expanded(
                child: CustomOutlinedButton(
                  text: checkAgainLabel,
                  isLoading: isChecking,
                  isDisabled: isPrimaryLoading,
                  onPressed: onCheckAgain,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
            ],
            Expanded(
              child: CustomButton(
                text: primaryLabel,
                isLoading: isPrimaryLoading,
                isDisabled: isPrimaryDisabled,
                onPressed: onPrimary,
              ),
            ),
          ],
        ),
        if (skipLabel != null)
          TextButton(
            onPressed: onSkip,
            child: Text(
              skipLabel,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}
