import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/animated_count_text.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/flow_score/view_models/floww_labels.dart';
import 'package:floww/core/guide/models/guide_step.dart';
import 'package:floww/core/guide/widgets/guide_target.dart';

class HomeBodyScore extends StatelessWidget {
  const HomeBodyScore({
    super.key,
    required this.percent,
    required this.isEmpty,
    required this.mode,
    required this.scoreWidth,
    required this.meterWidth,
    required this.noteWidth,
    this.needsCheckIn = false,
    this.caption,
    this.onCaptionTap,
    this.onCheckIn,
    this.onScoreTap,
    this.onModeTap,
  });

  final int percent;
  final bool isEmpty;
  final AppThemeMode mode;
  final double scoreWidth;
  final double meterWidth;
  final double noteWidth;
  final bool needsCheckIn;
  final String? caption;
  final VoidCallback? onCaptionTap;
  final VoidCallback? onCheckIn;
  final VoidCallback? onScoreTap;
  final VoidCallback? onModeTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final note = isEmpty
        ? FlowwLabels.checkInPrompt
        : needsCheckIn
        ? null
        : caption;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GuideTarget(
          id: GuideTargetId.homeFlowScore,
          child: PressScale(
            onTap: onScoreTap,
            child: SizedBox(
              width: scoreWidth,
              child: _ScoreValue(
                percent: isEmpty ? 0 : percent,
                valueWidth: noteWidth,
                meterWidth: meterWidth,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (!isEmpty)
          GuideTarget(
            id: GuideTargetId.homeMode,
            radius: AppRadius.sm,
            child: PressScale(
              onTap: onModeTap,
              child: _ModeHeadline(mode: mode),
            ),
          ),
        if (note != null) ...[
          if (!isEmpty) const SizedBox(height: AppSpacing.sm),
          PressScale(
            onTap: isEmpty ? onCheckIn : onCaptionTap,
            child: SizedBox(
              width: noteWidth,
              child: Text(
                FlowwLabels.stackedNote(note),
                style: AppTypography.bodySmallMediumTight.copyWith(
                  color: colors.textPrimary.withValues(
                    alpha: AppOpacity.mutedIcon,
                  ),
                ),
              ),
            ),
          ),
        ],
        if (isEmpty || needsCheckIn) ...[
          const SizedBox(height: AppSpacing.lg),
          IntrinsicWidth(
            child: PillButton(
              variant: PillButtonVariant.glass,
              height: AppSizes.s32,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              label: FlowwLabels.checkInAction,
              labelStyle: AppTypography.bodySmallSemiBold,
              labelColor: colors.primary,
              onPressed: onCheckIn,
            ),
          ),
        ],
      ],
    );
  }
}

class _ModeHeadline extends StatelessWidget {
  const _ModeHeadline({required this.mode});

  final AppThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.bodyMarker;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          mode.name.toUpperCase(),
          style: AppTypography.heading3SmallBold.copyWith(color: color),
        ),
        const SizedBox(width: AppSpacing.xxs),
        AppGlyph(
          AppIcons.chevronRight,
          size: AppIconSizes.xs,
          color: color,
          glow: false,
        ),
      ],
    );
  }
}

class _ScoreValue extends StatelessWidget {
  const _ScoreValue({
    required this.percent,
    required this.valueWidth,
    required this.meterWidth,
  });

  static const double _labelTracking = 1.2;
  static const Offset _digitInset = Offset(-AppSizes.s2, 0);

  final int percent;
  final double valueWidth;
  final double meterWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final muted = colors.textPrimary.withValues(alpha: AppOpacity.mutedIcon);
    final fillDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.bodyHeroFill;
    final valueStyle = AppTypography.displayNumeric.copyWith(
      color: colors.textPrimary,
      shadows: [
        Shadow(
          color: colors.primary.withValues(alpha: AppOpacity.barGlow),
          blurRadius: AppSizes.s16,
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FLOWW SCORE',
          style: AppTypography.labelSmallSemiBold.copyWith(
            color: muted,
            letterSpacing: _labelTracking,
          ),
        ),
        Transform.translate(
          offset: _digitInset,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: valueWidth),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Stack(
                    children: [
                      Visibility(
                        visible: false,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: Text('$percent', style: valueStyle),
                      ),
                      AnimatedCountText(
                        value: percent,
                        duration: fillDuration,
                        curve: AppMotion.bodyHeroFillCurve,
                        style: valueStyle,
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    '%',
                    style: AppTypography.heading4SemiBold.copyWith(
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        SizedBox(
          width: meterWidth,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: percent / 100),
            duration: fillDuration,
            curve: AppMotion.bodyHeroFillCurve,
            builder: (context, progress, child) => AppProgressBar(
              progress: progress,
              height: AppSizes.s4,
              trackColor: colors.textPrimary.withValues(
                alpha: AppOpacity.guideProgressTrack,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
