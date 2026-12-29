import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';

class AiFillButton extends StatelessWidget {
  const AiFillButton({super.key, required this.isLoading, this.onPressed});

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: 'Fill in the details with AI',
      excludeSemantics: isLoading,
      child: PillButton(
        label: 'AI Fill',
        icon: AppIcons.insight,
        labelStyle: AppTypography.captionSemiBold,
        width: AppSizes.s96,
        height: AppSizes.s32,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
        isLoading: isLoading,
        onPressed: onPressed,
      ),
    );
  }
}
