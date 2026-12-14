import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/cards/app_card.dart';

import '../providers/wearable_setup_provider.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WearableSetupSteps extends StatelessWidget {
  const WearableSetupSteps({super.key, required this.steps});

  final List<WearableSetupStep> steps;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final step in steps) ...[
            if (step != steps.first) const SizedBox(height: AppSpacing.xl2),
            _WearableSetupStepRow(step: step),
          ],
        ],
      ),
    );
  }
}

class _WearableSetupStepRow extends StatelessWidget {
  const _WearableSetupStepRow({required this.step});

  final WearableSetupStep step;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepBadge(number: step.number, isDone: step.isDone),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.title,
                style: context.textTheme.titleMedium?.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  step.detail,
                  key: ValueKey(step.detail),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: step.isDone && step.number == 3
                        ? colors.primary
                        : colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.number, required this.isDone});

  final int number;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      width: AppSizes.s28,
      height: AppSizes.s28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDone ? colors.primary : colors.backgroundSurface,
        border: Border.all(
          color: isDone ? colors.primary : colors.borderMedium,
        ),
      ),
      child: isDone
          ? AppGlyph(
              AppIcons.check,
              size: AppIconSizes.sm,
              color: context.scheme.onPrimary,
            )
          : Text(
              '$number',
              style: context.textTheme.labelLarge?.copyWith(
                color: colors.textPrimary,
              ),
            ),
    );
  }
}
