import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/animations/typewriter_text.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/widgets/premium_gate.dart';
import 'package:floww/core/premium/widgets/premium_locked_row.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/missed_workout_advice.dart';
import 'package:floww/core/workout/widgets/workout_tone_color.dart';

class WorkoutMissedReply extends StatefulWidget {
  const WorkoutMissedReply({
    super.key,
    required this.missed,
    required this.onClose,
    this.onOpen,
    this.onCatchUp,
    this.isCatchingUp = false,
  });

  static const String openLabel = 'See workout';

  final MissedWorkoutItem missed;
  final VoidCallback onClose;
  final VoidCallback? onOpen;
  final VoidCallback? onCatchUp;
  final bool isCatchingUp;

  @override
  State<WorkoutMissedReply> createState() => _WorkoutMissedReplyState();
}

class _WorkoutMissedReplyState extends State<WorkoutMissedReply> {
  bool _hasFinished = false;

  void _finishSpeaking() {
    if (mounted) setState(() => _hasFinished = true);
  }

  @override
  Widget build(BuildContext context) {
    final missed = widget.missed;
    final actionLabel = missed.actionLabel;
    final onOpen = widget.onOpen;
    final onCatchUp = widget.onCatchUp;
    final isSpeaking =
        !_hasFinished &&
        !MediaQuery.disableAnimationsOf(context) &&
        context.watch<PremiumAccessProvider>().canUse(
          PremiumCapability.adaptiveEngine,
        );

    return AppCard(
      variant: AppCardVariant.innerGlow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _ReplyHeader(
            missed: missed,
            isSpeaking: isSpeaking,
            onClose: widget.onClose,
          ),
          SizedBox(height: AppSpacing.xl),
          PremiumGate(
            capability: PremiumCapability.adaptiveEngine,
            placeholder: const SizedBox.shrink(),
            locked: const PremiumLockedRow(
              capability: PremiumCapability.adaptiveEngine,
              label: MissedWorkoutAdvice.lockedLabel,
            ),
            child: _ReplyText(missed: missed, onFinished: _finishSpeaking),
          ),
          if (actionLabel != null && onCatchUp != null) ...[
            SizedBox(height: AppSpacing.xl),
            PillButton(
              label: actionLabel,
              icon: AppIcons.reminder,
              height: AppSizes.s44,
              isLoading: widget.isCatchingUp,
              onPressed: widget.isCatchingUp ? null : onCatchUp,
            ),
          ],
          if (onOpen != null) ...[
            SizedBox(height: AppSpacing.xl),
            Divider(
              height: AppSizes.s1,
              thickness: AppSizes.s1,
              color: context.colors.borderSubtle,
            ),
            _ReplyFooter(missed: missed, onOpen: onOpen),
          ],
        ],
      ),
    );
  }
}

class _ReplyHeader extends StatelessWidget {
  const _ReplyHeader({
    required this.missed,
    required this.isSpeaking,
    required this.onClose,
  });

  final MissedWorkoutItem missed;
  final bool isSpeaking;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        WaveAvatarBadge(
          size: AppSizes.s40,
          contained: true,
          speaking: isSpeaking,
        ),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                missed.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelLargeSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                'Missed · ${missed.dateLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmallMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Semantics(
          button: true,
          label: 'Close',
          child: CircularHeaderButton(
            icon: AppIcons.close,
            size: AppSizes.s32,
            iconSize: AppIconSizes.sm,
            onPressed: onClose,
          ),
        ),
      ],
    );
  }
}

class _ReplyFooter extends StatelessWidget {
  const _ReplyFooter({required this.missed, required this.onOpen});

  static const int _metricCount = 2;

  final MissedWorkoutItem missed;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Text(
                [
                  for (final metric in missed.metrics.take(_metricCount))
                    metric.label,
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmallMedium.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Text(
              WorkoutMissedReply.openLabel,
              style: AppTypography.labelMediumSemiBold.copyWith(
                color: colors.primaryAlt,
              ),
            ),
            SizedBox(width: AppSpacing.xxs),
            AppGlyph(
              AppIcons.chevronRight,
              size: AppIconSizes.sm,
              color: colors.primaryAlt,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplyText extends StatelessWidget {
  const _ReplyText({required this.missed, required this.onFinished});

  final MissedWorkoutItem missed;
  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodyMediumRegular.copyWith(
      color: context.colors.textPrimary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          missed.adviceTitle,
          style: AppTypography.heading4SemiBold.copyWith(
            color: missed.adviceTone.resolve(context),
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        MediaQuery.disableAnimationsOf(context)
            ? Text(missed.advice, style: style)
            : TypewriterText(
                text: missed.advice,
                style: style,
                onFinished: onFinished,
              ),
      ],
    );
  }
}
