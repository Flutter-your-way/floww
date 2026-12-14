import 'package:flutter/material.dart';

import 'package:floww/core/workout/widgets/workout_photo_badge.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/app_card_pop.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/hero_title_text.dart';
import 'package:floww/core/workout/widgets/workout_photo_card.dart';
import 'package:floww/config/constants/app_icons.dart';

class ActiveProgramCard extends StatelessWidget {
  const ActiveProgramCard({super.key, required this.program, this.onTap});

  static const double _aspect = 1.1;

  final ActiveProgramItem program;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCardPop(
      child: AspectRatio(
        aspectRatio: _aspect,
        child: WorkoutPhotoCard(
          imageUrl: program.imageUrl,
          onTap: onTap,
          radius: AppRadius.xl2,
          padding: EdgeInsets.all(AppSpacing.xl2),
          alignment: Alignment.bottomLeft,
          borderColor: colors.primary,
          topTrailing: WorkoutPhotoBadge(
            label: program.isWave ? 'WAVE plan' : 'Your plan',
            icon: AppIcons.profile,
            showsWave: program.isWave,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                program.scheduleLabel,
                style: AppTypography.bodySmallExtraBold.copyWith(
                  color: colors.primary,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              HeroTitleText(
                text: program.name.toUpperCase(),
                style: AppTypography.heroTitleLarge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              AppProgressBar(
                progress: program.progress,
                trackColor: colors.borderSubtle,
                height: AppSizes.s6,
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      program.levelLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmallMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Text(
                    program.progressLabel,
                    style: AppTypography.bodySmallSemiBold.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
