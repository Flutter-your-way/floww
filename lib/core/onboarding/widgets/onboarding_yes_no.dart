import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';

class OnboardingYesNoCard extends StatelessWidget {
  const OnboardingYesNoCard({
    super.key,
    required this.question,
    required this.value,
    required this.onChanged,
  });

  final String question;
  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: colors.backgroundElevated,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: colors.borderMedium),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              question,
              style: AppTypography.bodyMediumSemiBold.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          OnboardingYesNoSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class OnboardingYesNoSwitch extends StatelessWidget {
  const OnboardingYesNoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const String yes = 'Yes';
  static const String no = 'No';
  static const String fallback = no;
  static const List<String> _options = [yes, no];

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.s120,
      child: AppGlassSegmentedControl<String>(
        items: _options,
        selected: value ?? fallback,
        labelOf: (option) => option,
        onSelected: onChanged,
        height: AppSizes.s40,
      ),
    );
  }
}
