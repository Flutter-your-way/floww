import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/widgets/hero_title_text.dart';

class ProgramPromptWaveCard extends StatelessWidget {
  const ProgramPromptWaveCard({
    super.key,
    required this.card,
    required this.onTap,
  });

  final WorkoutHeroCardItem card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final borderRadius = BorderRadius.circular(AppRadius.xl2);

    return PressScale(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.all(AppSpacing.xl2),
        decoration: AppShapes.decoration(
          color: colors.backgroundPrimary,
          borderRadius: borderRadius,
        ),
        foregroundDecoration: AppShapes.decoration(
          borderRadius: borderRadius,
          side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Center(child: WaveAvatarBadge(size: AppSizes.s96)),
            ),
            HeroTitleText(
              text: card.title.toUpperCase(),
              style: AppTypography.heroTitle.copyWith(
                color: colors.textPrimary,
              ),
            ),
            if (card.subtitle case final subtitle?) ...[
              SizedBox(height: AppSpacing.sm),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMediumRegular.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
