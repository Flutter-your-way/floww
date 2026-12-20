import 'package:flutter/material.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class HomeCardEmptyState extends StatelessWidget {
  const HomeCardEmptyState({
    super.key,
    required this.icon,
    required this.message,
    required this.buttonText,
    this.title,
    this.buttonIcon,
    this.isSecondaryAction = false,
    this.onPressed,
  });

  final IconData icon;
  final String message;
  final String buttonText;
  final String? title;
  final IconData? buttonIcon;
  final bool isSecondaryAction;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final title = this.title;

    return Column(
      children: [
        AppGlyph(icon, size: AppSizes.s40),
        SizedBox(height: AppSpacing.lg),
        if (title != null) ...[
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLargeBold.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
        ],
        Text(
          message,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        if (isSecondaryAction)
          PillButton(
            variant: PillButtonVariant.outline,
            width: double.infinity,
            height: BrightActionButton.height,
            label: buttonText,
            icon: buttonIcon,
            labelStyle: AppTypography.labelSmallSemiBold,
            onPressed: onPressed,
          )
        else
          BrightActionButton(
            label: buttonText,
            icon: buttonIcon,
            onPressed: onPressed,
          ),
      ],
    );
  }
}
