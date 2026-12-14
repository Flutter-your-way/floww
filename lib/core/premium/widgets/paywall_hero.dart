import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_orb_palette.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/step_reveal_item.dart';
import 'package:floww/config/widgets/effects/animated_orb.dart';

class PaywallHero extends StatelessWidget {
  const PaywallHero({
    super.key,
    required this.eyebrow,
    required this.headline,
    required this.subtitle,
    required this.orbPresence,
    required this.textPresence,
  });

  final String eyebrow;
  final String headline;
  final String subtitle;
  final Animation<double> orbPresence;
  final Animation<double> textPresence;

  static const double _orbBox = AppSizes.s96;
  static const double _orbSize = _orbBox * 1.8;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepRevealItem(
          presence: orbPresence,
          child: const SizedBox(
            height: _orbBox,
            child: Center(
              child: OverflowBox(
                maxWidth: _orbSize,
                maxHeight: _orbSize,
                child: AnimatedOrb(
                  size: _orbSize,
                  palette: AppOrbPalette.flow,
                  showWave: true,
                  playIntro: false,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        StepRevealItem(
          presence: textPresence,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                eyebrow,
                textAlign: TextAlign.center,
                style: AppTypography.labelLargeSemiBold.copyWith(
                  color: colors.primary,
                  letterSpacing: AppSizes.s2,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                headline,
                textAlign: TextAlign.center,
                style: context.textTheme.displayMedium,
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
