import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_orb_palette.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/config/widgets/animations/staggered_reveal_mixin.dart';
import 'package:floww/config/widgets/animations/step_reveal_item.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/effects/animated_orb.dart';

import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/cards/app_info_note.dart';

import '../models/onboarding_analysis.dart';
import '../models/onboarding_models.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'onboarding_scroll_fade.dart';

const double _orbBoxSize = AppSizes.s100 * 2;
const double _orbSize = _orbBoxSize * 1.6;

class OnboardingBlueprintScreen extends StatefulWidget {
  const OnboardingBlueprintScreen({
    super.key,
    required this.title,
    required this.analysis,
    required this.program,
    required this.targets,
    required this.onAdjustTarget,
    required this.onEnter,
    this.showsLearningLine = true,
    this.doctorNote,
    this.isSubmitting = false,
    this.error,
  });

  final String title;
  final OnboardingAnalysis analysis;
  final BlueprintProgram program;
  final List<BlueprintTarget> targets;
  final void Function(BlueprintTargetKind kind, {required bool up})
  onAdjustTarget;
  final VoidCallback onEnter;
  final bool showsLearningLine;
  final String? doctorNote;
  final bool isSubmitting;
  final String? error;

  static const String learningLine = 'WAVE is learning you · day 1 of 14';

  @override
  State<OnboardingBlueprintScreen> createState() =>
      _OnboardingBlueprintScreenState();
}

class _OnboardingBlueprintScreenState extends State<OnboardingBlueprintScreen>
    with SingleTickerProviderStateMixin, StaggeredRevealMixin {
  @override
  int get revealCount => 11;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final analysis = widget.analysis;
    final error = widget.error;
    final note = widget.doctorNote;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppGradientTokens.blueprintBackground,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: OnboardingScrollFade(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StepRevealItem(
                        presence: presence(0),
                        child: Text(
                          'YOUR FLOWW BLUEPRINT',
                          textAlign: TextAlign.center,
                          style: AppTypography.labelLargeSemiBold.copyWith(
                            color: colors.textSubtle,
                            letterSpacing: AppSizes.s1,
                          ),
                        ),
                      ),
                      StepRevealItem(
                        presence: presence(1),
                        child: const _BlueprintOrb(),
                      ),
                      StepRevealItem(
                        presence: presence(2),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.title,
                            textAlign: TextAlign.center,
                            style: context.textTheme.displayLarge?.copyWith(
                              color: colors.textPrimary,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.md),
                      StepRevealItem(
                        presence: presence(3),
                        child: Text(
                          analysis.headline.isEmpty
                              ? 'Designed by WAVE just for you'
                              : analysis.headline,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelLargeMedium.copyWith(
                            color: colors.textSubtle,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.xl3),
                      StepRevealItem(
                        presence: presence(4),
                        child: _StartingPointCard(
                          blueprint: analysis.blueprint,
                          learningLine: widget.showsLearningLine
                              ? OnboardingBlueprintScreen.learningLine
                              : null,
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                      StepRevealItem(
                        presence: presence(5),
                        child: const _PlacementCard(),
                      ),
                      SizedBox(height: AppSpacing.lg),
                      StepRevealItem(
                        presence: presence(6),
                        child: _ProgramCard(program: widget.program),
                      ),
                      SizedBox(height: AppSpacing.lg),
                      StepRevealItem(
                        presence: presence(7),
                        child: _TargetsCard(
                          targets: widget.targets,
                          onAdjust: widget.onAdjustTarget,
                        ),
                      ),
                      if (analysis.insights.isNotEmpty) ...[
                        SizedBox(height: AppSpacing.lg),
                        StepRevealItem(
                          presence: presence(8),
                          child: _InsightsCard(insights: analysis.insights),
                        ),
                      ],
                      if (note != null) ...[
                        SizedBox(height: AppSpacing.lg),
                        StepRevealItem(
                          presence: presence(9),
                          child: AppInfoNote(text: note, icon: AppIcons.info),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: StepRevealItem(
                  presence: presence(10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (error != null) ...[
                        SizedBox(height: AppSpacing.lg),
                        Text(
                          error,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colors.destructive,
                          ),
                        ),
                      ],
                      SizedBox(height: AppSpacing.lg),
                      CustomButton(
                        text: 'Save my plan',
                        trailingIcon: AppIcons.arrowRight,
                        isLoading: widget.isSubmitting,
                        onPressed: widget.onEnter,
                      ),
                      SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlueprintOrb extends StatelessWidget {
  const _BlueprintOrb();

  static const double _minHeight = AppSizes.s96;

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        SizedBox(width: double.infinity, height: _minHeight),
        Positioned.fill(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox.square(
                dimension: _orbBoxSize,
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
        ),
      ],
    );
  }
}

class _BlueprintTile extends StatelessWidget {
  const _BlueprintTile({required this.child, this.gradient});

  final Widget child;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: AppShapes.decoration(
        color: gradient == null ? colors.backgroundSecondary : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xl,
        ),
        child: child,
      ),
    );
  }
}

class _TileHeader extends StatelessWidget {
  const _TileHeader({this.icon, required this.title, this.leading});

  final IconData? icon;
  final String title;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.lg,
      children: [
        leading ??
            AppGlyph(
              icon,
              size: AppIconSizes.md,
              color: context.colors.textPrimary,
            ),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleLarge,
          ),
        ),
      ],
    );
  }
}

class _StartingPointCard extends StatelessWidget {
  const _StartingPointCard({required this.blueprint, this.learningLine});

  final OnboardingBlueprint blueprint;
  final String? learningLine;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final start = blueprint.startingPoint;
    final line = learningLine;
    return _BlueprintTile(
      gradient: context.gradients.glowCard,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: start.score.toDouble()),
        duration: AppMotion.blueprintScore,
        curve: AppMotion.blueprintScoreCurve,
        builder: (context, score, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: _TileHeader(
                    icon: AppIcons.bolt,
                    title: 'Your starting point',
                  ),
                ),
                Text(
                  '${score.round()}',
                  style: AppTypography.displayNumericSmall.copyWith(
                    fontSize: AppSizes.s40,
                    color: colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
            _FlowScoreBar(progress: score / 100),
            if (line != null) ...[
              SizedBox(height: AppSpacing.md),
              Text(
                line,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textSubtle,
                ),
              ),
            ],
            if (blueprint.flowScoreReason.isNotEmpty) ...[
              SizedBox(height: AppSpacing.lg),
              Text(
                blueprint.flowScoreReason,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textSubtle,
                ),
              ),
            ],
            SizedBox(height: AppSpacing.xl),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _BlueprintStat(
                      label: 'WEEK 1',
                      value: start.foundationBlock
                          ? 'Foundation'
                          : '${start.dosePercent}% volume',
                    ),
                  ),
                  VerticalDivider(
                    width: AppSpacing.xl4,
                    thickness: AppSizes.s1,
                    color: colors.borderMedium,
                  ),
                  Expanded(
                    child: _BlueprintStat(
                      label: 'WORKOUT SPLIT',
                      value: blueprint.workoutSplit,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlacementCard extends StatelessWidget {
  const _PlacementCard();

  @override
  Widget build(BuildContext context) {
    return _BlueprintTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          const _TileHeader(icon: AppIcons.target, title: "Today's mode"),
          Text(
            'Placement & calibration session',
            style: context.textTheme.titleMedium,
          ),
          Text(
            "Today I'm learning your numbers.",
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.textSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.program});

  final BlueprintProgram program;

  @override
  Widget build(BuildContext context) {
    return _BlueprintTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          const _TileHeader(icon: AppIcons.program, title: 'Your program'),
          Text(program.title, style: context.textTheme.titleMedium),
          Text(
            program.detail,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.textSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetsCard extends StatelessWidget {
  const _TargetsCard({required this.targets, required this.onAdjust});

  final List<BlueprintTarget> targets;
  final void Function(BlueprintTargetKind kind, {required bool up}) onAdjust;

  @override
  Widget build(BuildContext context) {
    return _BlueprintTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _TileHeader(icon: AppIcons.nutrition, title: 'Daily targets'),
          for (final target in targets) ...[
            SizedBox(height: AppSpacing.lg),
            _TargetRow(
              target: target,
              onDecrease: target.canDecrease
                  ? () => onAdjust(target.kind, up: false)
                  : null,
              onIncrease: target.canIncrease
                  ? () => onAdjust(target.kind, up: true)
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({required this.target, this.onDecrease, this.onIncrease});

  final BlueprintTarget target;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xxs,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: AppSpacing.md,
                children: [
                  Text(
                    target.label,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: colors.textSubtle,
                    ),
                  ),
                  Flexible(
                    child: RollingText(
                      text: '${target.value} ${target.unit}',
                      style: context.textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                target.why,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textSubtle,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        CircularHeaderButton(
          icon: AppIcons.minus,
          size: AppSizes.s32,
          iconSize: AppIconSizes.sm,
          repeatOnHold: true,
          onPressed: onDecrease,
        ),
        SizedBox(width: AppSpacing.sm),
        CircularHeaderButton(
          icon: AppIcons.plus,
          size: AppSizes.s32,
          iconSize: AppIconSizes.sm,
          repeatOnHold: true,
          onPressed: onIncrease,
        ),
      ],
    );
  }
}

class _InsightsCard extends StatelessWidget {
  const _InsightsCard({required this.insights});

  final List<OnboardingInsight> insights;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _BlueprintTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _TileHeader(
            title: 'From WAVE',
            leading: WaveAvatarBadge(size: AppSizes.s28, contained: true),
          ),
          for (final insight in insights) ...[
            SizedBox(height: AppSpacing.lg),
            Text(insight.title, style: context.textTheme.titleSmall),
            SizedBox(height: AppSpacing.xs),
            Text(
              insight.body,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.textSubtle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BlueprintStat extends StatelessWidget {
  const _BlueprintStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.textSubtle,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleLarge,
        ),
      ],
    );
  }
}

class _FlowScoreBar extends StatelessWidget {
  const _FlowScoreBar({required this.progress});

  final double progress;

  static const double _thumbWidth = AppSizes.s8;
  static const double _thumbBorder = AppSizes.s2;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fraction = progress.clamp(0.0, 1.0);
    return SizedBox(
      height: AppSizes.s24,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final fillWidth = width * fraction;
          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: AppSizes.s16,
                decoration: AppShapes.decoration(
                  color: colors.borderSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              Container(
                width: fillWidth,
                height: AppSizes.s16,
                decoration: AppShapes.decoration(
                  gradient: AppGradientTokens.flowScoreFill,
                  borderRadius: BorderRadius.horizontal(
                    left: const Radius.circular(AppRadius.full),
                    right: fraction >= 1
                        ? const Radius.circular(AppRadius.full)
                        : Radius.zero,
                  ),
                ),
              ),
              if (fraction > 0)
                Positioned(
                  left: (fillWidth - _thumbWidth / 2).clamp(
                    0.0,
                    width - _thumbWidth,
                  ),
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: _thumbWidth,
                    decoration: AppShapes.decoration(
                      color: colors.primaryDeep,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      side: BorderSide(
                        color: colors.textPrimary,
                        width: _thumbBorder,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
