import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class PasswordVisibilityButton extends StatelessWidget {
  const PasswordVisibilityButton({
    super.key,
    required this.obscured,
    required this.onPressed,
  });

  final bool obscured;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: AppGlyph(
        obscured ? AppIcons.eyeOff : AppIcons.eye,
        color: context.colors.textSecondary,
        size: AppIconSizes.md,
      ),
    );
  }
}
