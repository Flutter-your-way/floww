import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';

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
    final flagged = value == OnboardingYesNoSwitch.yes;
    return AnimatedContainer(
      duration: AppMotion.segment,
      curve: AppMotion.segmentCurve,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: flagged
            ? Color.alphaBlend(
                colors.primary.withValues(alpha: AppOpacity.tintFill),
                colors.backgroundSurface,
              )
            : colors.backgroundElevated,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(
          color: flagged
              ? colors.primary.withValues(alpha: AppOpacity.accentCardBorder)
              : colors.borderMedium,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: AppMotion.segmentLabel,
              curve: Curves.easeOut,
              style: AppTypography.bodyMediumSemiBold.copyWith(
                color: colors.textPrimary,
              ),
              child: Text(question),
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
  static const List<String> _options = [yes, no];

  final String? value;
  final ValueChanged<String> onChanged;

  void _pick(String option) {
    if (option == value) return;
    HapticManager.selection();
    onChanged(option);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final index = _options.indexOf(value ?? '');
    final radius = BorderRadius.circular(AppRadius.full);
    return Container(
      width: AppSizes.s120,
      height: AppSizes.s40,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: AppShapes.decoration(
        color: colors.backgroundPrimary,
        borderRadius: radius,
        side: BorderSide(color: colors.borderMedium),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: AppMotion.segment,
            curve: AppMotion.segmentCurve,
            alignment: index == 1
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 1 / _options.length,
              heightFactor: 1,
              child: AnimatedOpacity(
                duration: AppMotion.segmentLabel,
                opacity: index < 0 ? 0 : 1,
                child: _YesNoThumb(isYes: index == 0, radius: radius),
              ),
            ),
          ),
          Row(
            children: [
              for (final option in _options)
                Expanded(
                  child: _YesNoLabel(
                    label: option,
                    isSelected: option == value,
                    onTap: () => _pick(option),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _YesNoThumb extends StatelessWidget {
  const _YesNoThumb({required this.isYes, required this.radius});

  final bool isYes;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: AppShapes.decoration(
            color: colors.textPrimary,
            borderRadius: radius,
          ),
        ),
        AnimatedOpacity(
          duration: AppMotion.segmentLabel,
          curve: Curves.easeOut,
          opacity: isYes ? 1 : 0,
          child: DecoratedBox(
            decoration: AppShapes.decoration(
              gradient: context.gradients.primaryButton,
              borderRadius: radius,
            ),
          ),
        ),
      ],
    );
  }
}

class _YesNoLabel extends StatelessWidget {
  const _YesNoLabel({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.segmentLabel,
            curve: Curves.easeOut,
            style: AppTypography.labelMediumSemiBold.copyWith(
              color: isSelected
                  ? colors.backgroundSecondary
                  : colors.textTertiary,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
