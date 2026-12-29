import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/wave/models/wave_plan_build.dart';
import 'package:floww/core/wave/widgets/wave_card.dart';
import 'package:floww/core/wave/widgets/wave_plan_mapping_week.dart';
import 'package:floww/core/wave/widgets/wave_shimmer_text.dart';
import 'package:floww/core/wave/widgets/wave_thinking_indicator.dart';

class WavePlanBuildingCard extends StatelessWidget {
  const WavePlanBuildingCard({super.key, required this.progress});

  final WavePlanBuild progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      liveRegion: true,
      label: '${progress.title}. ${progress.stepLabel}',
      child: ExcludeSemantics(
        child: WaveCard(
          borderColor: colors.primary,
          header: _Header(progress: progress),
          sections: [
            WaveCardSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppProgressBar(
                    animated: true,
                    progress: progress.fraction,
                    height: AppSizes.s8,
                    trackColor: colors.backgroundElevated,
                  ),
                  for (final (index, step) in progress.steps.indexed) ...[
                    SizedBox(height: AppSpacing.lg),
                    _StepRow(
                      label: step,
                      isDone: index < progress.index,
                      isReached: index <= progress.index,
                    ),
                  ],
                ],
              ),
            ),
            AnimatedSize(
              duration: AppMotion.expand,
              curve: AppMotion.expandCurve,
              alignment: Alignment.topCenter,
              child: progress.showsWeek
                  ? WaveCardSection(
                      child: WavePlanMappingWeek(days: progress.week),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.progress});

  final WavePlanBuild progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const WaveBreathingOrb(size: AppSizes.s48),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: WaveShimmerText(
            text: progress.title,
            style: AppTypography.bodyLargeBold,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Text(
          progress.percentLabel,
          style: AppTypography.bodyMediumBold.copyWith(
            color: context.colors.primary,
          ),
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.isDone,
    required this.isReached,
  });

  final String label;
  final bool isDone;
  final bool isReached;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: AppMotion.expand,
      opacity: isReached ? 1 : AppOpacity.disabled,
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: AppMotion.expand,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: AppGlyph(
              isDone ? AppIcons.check : AppIcons.unchecked,
              key: ValueKey(isDone),
              size: AppIconSizes.sm,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
