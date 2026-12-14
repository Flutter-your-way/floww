import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/premium/models/paywall_view_data.dart';

class PaywallTrialTimeline extends StatelessWidget {
  const PaywallTrialTimeline({
    super.key,
    required this.title,
    required this.steps,
  });

  final String title;
  final List<PaywallTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTypography.bodyMediumSemiBold.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < steps.length; i++)
                Expanded(
                  child: _TimelineStep(
                    step: steps[i],
                    isFirst: i == 0,
                    isLast: i == steps.length - 1,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.step,
    required this.isFirst,
    required this.isLast,
  });

  final PaywallTimelineStep step;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _TimelineConnector(visible: !isFirst)),
            _TimelineNode(icon: step.icon, isActive: isFirst),
            Expanded(child: _TimelineConnector(visible: !isLast)),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        Text(
          step.label.toUpperCase(),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.captionSemiBold.copyWith(
            color: isFirst ? colors.primary : colors.textSubtle,
            letterSpacing: AppSizes.s1,
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Text(
            step.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmallSemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelineConnector extends StatelessWidget {
  const _TimelineConnector({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.s2,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: visible ? context.colors.borderMedium : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
    );
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({required this.icon, required this.isActive});

  final IconData icon;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: AppSizes.s36,
      height: AppSizes.s36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? colors.bgTinted : colors.backgroundSurface,
        border: Border.all(
          color: isActive ? colors.borderGlow : colors.borderSubtle,
          width: AppSizes.s1,
        ),
      ),
      child: AppGlyph(icon, size: AppIconSizes.xs),
    );
  }
}
