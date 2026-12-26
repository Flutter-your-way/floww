import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/achievements/widgets/achievement_xp_reward.dart';

class AchievementUnlockCopy extends StatelessWidget {
  const AchievementUnlockCopy({
    super.key,
    required this.progress,
    required this.headline,
    required this.badge,
    required this.message,
    required this.xpAmount,
    required this.xpUnit,
    required this.metal,
  });

  final Animation<double> progress;
  final String headline;
  final String badge;
  final String message;
  final String xpAmount;
  final String xpUnit;
  final List<Color> metal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeadlinePop(
          progress: progress,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              headline,
              maxLines: 1,
              style: AppTypography.heroTitleLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        UnlockRise(
          progress: progress,
          interval: AppMotion.unlockBadgeIn,
          child: Text.rich(
            TextSpan(
              text: 'You earned the ',
              children: [
                TextSpan(
                  text: badge,
                  style: AppTypography.heading4SemiBold.copyWith(
                    color: metal[1],
                  ),
                ),
                const TextSpan(text: ' badge'),
              ],
            ),
            textAlign: TextAlign.center,
            style: AppTypography.heading4SemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.md),
        UnlockRise(
          progress: progress,
          interval: AppMotion.unlockMessageIn,
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLargeMedium.copyWith(
              color: colors.textSubtle,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        UnlockRise(
          progress: progress,
          interval: AppMotion.unlockXpIn,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AchievementXpReward(
              progress: progress,
              amount: xpAmount,
              unit: xpUnit,
              metal: metal,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeadlinePop extends StatelessWidget {
  const _HeadlinePop({required this.progress, required this.child});

  final Animation<double> progress;
  final Widget child;

  static const double _startScale = 0.5;
  static const double _fadeSpeed = 2.5;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final shown = AppMotion.unlockHeadlineIn.transform(progress.value);
        final popped = AppMotion.unlockHeadlineCurve.transform(shown);
        return Opacity(
          opacity: (shown * _fadeSpeed).clamp(0.0, 1.0),
          child: Transform.scale(
            scale: _startScale + (1 - _startScale) * popped,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class UnlockRise extends StatelessWidget {
  const UnlockRise({
    super.key,
    required this.progress,
    required this.interval,
    required this.child,
  });

  final Animation<double> progress;
  final Interval interval;
  final Widget child;

  static const double _rise = AppSpacing.xl;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final shown = interval.transform(progress.value);
        return Opacity(
          opacity: shown,
          child: Transform.translate(
            offset: Offset(0, (1 - shown) * _rise),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
