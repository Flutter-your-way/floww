import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/app_card_pop.dart';
import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/exercise_video_surface.dart';
import 'package:floww/config/entities/exercise_video_entity.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/workout/widgets/active_chip_frame.dart';
import 'package:floww/core/workout/widgets/active_metric_pill.dart';
import 'package:floww/config/constants/app_icons.dart';

class ActiveSetCard extends StatelessWidget {
  const ActiveSetCard({
    super.key,
    required this.name,
    required this.metricValue,
    required this.metricDetail,
    this.metricPrefix,
    required this.statusLabel,
    required this.clockLabel,
    required this.clockCaption,
    required this.isPaused,
    required this.onAction,
    this.imageUrl,
    this.video,
    this.isVideoLoading = false,
    this.fallbackIcon = AppIcons.workouts,
    this.actionIcon = AppIcons.more,
    this.eyebrow,
    this.progress,
    this.footer,
  });

  static const double _videoAspectRatio = 4 / 5;

  final String name;
  final String metricValue;
  final String metricDetail;
  final String? metricPrefix;
  final String statusLabel;
  final String clockLabel;
  final String clockCaption;
  final bool isPaused;
  final VoidCallback onAction;
  final String? imageUrl;
  final ExerciseVideo? video;
  final bool isVideoLoading;
  final IconData fallbackIcon;
  final IconData actionIcon;
  final String? eyebrow;
  final double? progress;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = this.progress;
    final footer = this.footer;

    return AppCardPop(
      child: AppCard(
        variant: AppCardVariant.sunken,
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: _videoAspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ExerciseVideoSurface(
                      imageUrl: imageUrl,
                      video: video,
                      isLoading: isVideoLoading,
                      fallbackIcon: fallbackIcon,
                      fallbackIconSize: AppSizes.s64,
                    ),
                    Positioned(
                      top: AppSpacing.lg,
                      left: AppSpacing.lg,
                      right: AppSpacing.lg,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            child: _SetStatusPill(
                              setLabel: statusLabel,
                              isPaused: isPaused,
                            ),
                          ),
                          SizedBox(width: AppSpacing.md),
                          CircularHeaderButton(
                            icon: actionIcon,
                            iconColor: colors.textPrimary,
                            backgroundColor: colors.scrim,
                            borderColor: colors.borderMedium,
                            onPressed: onAction,
                          ),
                        ],
                      ),
                    ),
                    if (progress != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: AppProgressBar(
                          progress: progress,
                          height: AppSizes.s4,
                          trackColor: colors.scrim,
                          smooth: true,
                          flush: true,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ActiveSetPanel(
                      name: name,
                      eyebrow: eyebrow,
                      metricValue: metricValue,
                      metricDetail: metricDetail,
                      metricPrefix: metricPrefix,
                      clockLabel: clockLabel,
                      clockCaption: clockCaption,
                      isPaused: isPaused,
                    ),
                    if (footer != null) ...[
                      SizedBox(height: AppSpacing.xl),
                      footer,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveSetPanel extends StatelessWidget {
  const _ActiveSetPanel({
    required this.name,
    required this.metricValue,
    required this.metricDetail,
    this.metricPrefix,
    required this.clockLabel,
    required this.clockCaption,
    required this.isPaused,
    this.eyebrow,
  });

  final String name;
  final String? eyebrow;
  final String metricValue;
  final String metricDetail;
  final String? metricPrefix;
  final String clockLabel;
  final String clockCaption;
  final bool isPaused;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final eyebrow = this.eyebrow;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmallMedium.copyWith(
                    color: colors.primary,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
              ],
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.heading4SemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.md),
              ActiveMetricPill(
                value: metricValue,
                detail: metricDetail,
                prefix: metricPrefix,
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.lg),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AnimatedOpacity(
              opacity: isPaused ? AppMotion.pausedOpacity : 1,
              duration: AppMotion.expand,
              curve: AppMotion.expandCurve,
              child: RollingText(
                text: clockLabel,
                style: AppTypography.heading1.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            Text(
              clockCaption,
              style: AppTypography.bodySmallMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SetStatusPill extends StatelessWidget {
  const _SetStatusPill({required this.setLabel, required this.isPaused});

  final String setLabel;
  final bool isPaused;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ActiveChipFrame(
      borderColor: isPaused ? colors.borderMedium : colors.borderGlow,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LiveDot(isPaused: isPaused),
          SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              '${setLabel.toUpperCase()} · '
              '${isPaused ? 'PAUSED' : 'IN PROGRESS'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmallSemiBold.copyWith(
                color: isPaused ? colors.textSecondary : colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot({required this.isPaused});

  final bool isPaused;

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  static const Duration _period = Duration(milliseconds: 900);
  static const double _minOpacity = 0.25;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _period,
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _LiveDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPaused != widget.isPaused) _sync();
  }

  void _sync() {
    if (widget.isPaused) {
      _controller.value = 1;
      _controller.stop();
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FadeTransition(
      opacity: Tween<double>(begin: _minOpacity, end: 1).animate(_controller),
      child: Container(
        width: AppSizes.s8,
        height: AppSizes.s8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.isPaused ? colors.textSecondary : colors.primary,
        ),
      ),
    );
  }
}
