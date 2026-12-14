import 'package:flutter/material.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class HomeCardEmptyState extends StatelessWidget {
  const HomeCardEmptyState({
    super.key,
    required this.icon,
    required this.message,
    required this.buttonText,
    this.buttonIcon,
    this.onPressed,
  });

  final IconData icon;
  final String message;
  final String buttonText;
  final IconData? buttonIcon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppGlyph(icon, size: AppSizes.s40),
        SizedBox(height: AppSpacing.lg),
        Text(
          message,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        BrightActionButton(
          label: buttonText,
          icon: buttonIcon,
          onPressed: onPressed,
        ),
      ],
    );
  }
}
