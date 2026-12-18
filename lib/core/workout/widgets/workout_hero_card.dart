import 'package:flutter/material.dart';

import 'package:floww/core/workout/widgets/workout_photo_badge.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/widgets/difficulty_bolts.dart';
import 'package:floww/core/workout/widgets/hero_title_text.dart';
import 'package:floww/core/workout/widgets/workout_meta_pill.dart';
import 'package:floww/core/workout/widgets/workout_photo_card.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WorkoutHeroCard extends StatelessWidget {
  const WorkoutHeroCard({
    super.key,
    required this.card,
    this.onTap,
    this.titleStyle = AppTypography.heroTitle,
    this.subtitleLines = 2,
  });

  final WorkoutHeroCardItem card;
  final VoidCallback? onTap;
  final TextStyle titleStyle;
  final int subtitleLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badge = card.badgeLabel;

    return WorkoutPhotoCard(
      imageUrl: card.imageUrl,
      onTap: onTap,
      radius: AppRadius.xl2,
      padding: EdgeInsets.all(AppSpacing.xl2),
      alignment: Alignment.bottomLeft,
      borderColor: card.isCurrent ? colors.primary : null,
      topTrailing: card.isLocked
          ? const _LockBadge()
          : badge == null
          ? null
          : WorkoutPhotoBadge(
              label: badge,
              icon: card.isDone
                  ? AppIcons.check
                  : card.isCurrent
                  ? AppIcons.play
                  : AppIcons.plus,
            ),
      child: _HeroCardBody(
        card: card,
        titleStyle: titleStyle,
        subtitleLines: subtitleLines,
      ),
    );
  }
}

class _HeroCardBody extends StatelessWidget {
  const _HeroCardBody({
    required this.card,
    required this.titleStyle,
    required this.subtitleLines,
  });

  final WorkoutHeroCardItem card;
  final TextStyle titleStyle;
  final int subtitleLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final eyebrow = card.eyebrow;
    final subtitle = card.subtitle;
    final meta = card.metaLabel;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null || card.bolts > 0) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (eyebrow != null)
                Text(
                  eyebrow,
                  style: AppTypography.bodySmallExtraBold.copyWith(
                    color: colors.primary,
                  ),
                ),
              if (eyebrow != null && card.bolts > 0)
                SizedBox(width: AppSpacing.xs),
              if (card.bolts > 0) DifficultyBolts(count: card.bolts),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
        ],
        HeroTitleText(
          text: card.title.toUpperCase(),
          style: titleStyle.copyWith(color: colors.textPrimary),
        ),
        if (subtitle != null && subtitle.isNotEmpty) ...[
          SizedBox(height: AppSpacing.sm),
          Text(
            subtitle,
            maxLines: subtitleLines,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMediumRegular.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
        if (meta != null) ...[
          SizedBox(height: AppSpacing.lg),
          WorkoutMetaPill(icon: card.metaIcon, label: meta),
        ],
      ],
    );
  }
}

class _LockBadge extends StatelessWidget {
  const _LockBadge();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: AppSizes.s32,
      height: AppSizes.s32,
      decoration: AppShapes.decoration(
        color: colors.scrim,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: AppGlyph(
        AppIcons.lock,
        size: AppIconSizes.sm,
        color: colors.textPrimary,
      ),
    );
  }
}
