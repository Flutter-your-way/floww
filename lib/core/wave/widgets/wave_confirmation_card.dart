import 'package:flutter/material.dart';

import 'package:floww/config/widgets/images/status_mark_badge.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/app_card_pop.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/core/wave/models/wave_card_data.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WaveConfirmationCard extends StatelessWidget {
  const WaveConfirmationCard({
    super.key,
    required this.title,
    required this.detail,
    this.tone = WaveConfirmationTone.success,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.undoLabel,
    this.onUndo,
  });

  final String title;
  final String detail;
  final WaveConfirmationTone tone;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final String? undoLabel;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final actionLabel = this.actionLabel;
    final undoLabel = this.undoLabel;
    final colors = context.colors;
    final accent = switch (tone) {
      WaveConfirmationTone.success => colors.success,
      WaveConfirmationTone.water => colors.hydrationAccent,
      WaveConfirmationTone.memory => colors.primary,
      WaveConfirmationTone.warning => colors.warning,
      WaveConfirmationTone.premium => colors.accentViolet,
    };
    final action = actionLabel == null
        ? null
        : _WaveConfirmationButton(
            label: actionLabel,
            icon: actionIcon,
            accent: accent,
            onPressed: onAction,
          );
    final undo = undoLabel == null
        ? null
        : _WaveConfirmationButton(
            label: undoLabel,
            icon: AppIcons.sync,
            accent: accent,
            onPressed: onUndo,
          );
    final stacked = action != null && undo != null;

    return AppCardPop(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        decoration: AppShapes.decoration(
          color: Color.alphaBlend(
            accent.withValues(alpha: AppOpacity.tintFill),
            colors.backgroundSecondary,
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: accent.withValues(alpha: AppOpacity.innerGlow),
            width: AppSizes.s1,
          ),
        ),
        child: Row(
          crossAxisAlignment: stacked
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            _WaveConfirmationBadge(tone: tone, accent: accent),
            SizedBox(width: AppSpacing.lg),
            Flexible(
              fit: stacked ? FlexFit.loose : FlexFit.tight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMediumBold.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    detail,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.textSubtle,
                    ),
                  ),
                  if (stacked) ...[
                    SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        action,
                        SizedBox(width: AppSpacing.md),
                        undo,
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (!stacked && (action ?? undo) != null) ...[
              SizedBox(width: AppSpacing.md),
              (action ?? undo)!,
            ],
          ],
        ),
      ),
    );
  }
}

class _WaveConfirmationButton extends StatelessWidget {
  const _WaveConfirmationButton({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onPressed,
  });

  final String label;
  final IconData? icon;
  final Color accent;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return PillButton(
      variant: PillButtonVariant.glass,
      label: label,
      icon: icon,
      iconColor: accent,
      height: AppSizes.s32,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      labelStyle: AppTypography.bodySmallSemiBold,
      labelColor: context.colors.textPrimary,
      onPressed: onPressed,
    );
  }
}

class _WaveConfirmationBadge extends StatelessWidget {
  const _WaveConfirmationBadge({required this.tone, required this.accent});

  final WaveConfirmationTone tone;
  final Color accent;

  static const double _size = AppSizes.s32;
  static const double _iconSize = AppIconSizes.md;

  @override
  Widget build(BuildContext context) {
    final foreground = context.colors.backgroundPrimary;
    if (tone == WaveConfirmationTone.success) {
      return const StatusMarkBadge(size: _size, iconSize: AppIconSizes.sm);
    }

    return Container(
      height: _size,
      width: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: AppOpacity.buttonGlowStrong),
            blurRadius: AppSizes.s12,
            spreadRadius: -AppSizes.s2,
          ),
        ],
      ),
      child: switch (tone) {
        WaveConfirmationTone.water => AppGlyph(
          AppIcons.hydrate,
          size: _iconSize,
        ),
        WaveConfirmationTone.success => const SizedBox.shrink(),
        WaveConfirmationTone.memory => AppGlyph(
          AppIcons.insight,
          color: foreground,
          size: _iconSize,
        ),
        WaveConfirmationTone.warning => AppGlyph(
          AppIcons.warning,
          color: foreground,
          size: _iconSize,
        ),
        WaveConfirmationTone.premium => AppGlyph(
          AppIcons.insight,
          color: foreground,
          size: _iconSize,
        ),
      },
    );
  }
}
