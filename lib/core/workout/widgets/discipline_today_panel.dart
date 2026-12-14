import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/chips/app_status_chip.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/widgets/program_section_heading.dart';
import 'package:floww/core/workout/widgets/workout_hero_rail.dart';
import 'package:floww/core/workout/widgets/workout_shift_card.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class DisciplineTodayPanel extends StatelessWidget {
  const DisciplineTodayPanel({
    super.key,
    required this.today,
    required this.onGoToPlan,
    required this.onOpenSession,
    required this.onOpenCard,
  });

  final DisciplineTodayItem today;
  final VoidCallback onGoToPlan;
  final ValueChanged<DisciplineSessionItem> onOpenSession;
  final ValueChanged<WorkoutHeroCardItem> onOpenCard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkoutShiftCard(
          icon: AppIcons.calendar,
          title: today.title,
          message: today.message,
          actionLabel: today.planActionLabel,
          onAction: onGoToPlan,
        ),
        if (today.sessions.isNotEmpty) ...[
          SizedBox(height: AppSpacing.xl3),
          const ProgramSectionHeading(label: 'Done today'),
          SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < today.sessions.length; i++) ...[
            if (i > 0) SizedBox(height: AppSpacing.md),
            _SessionRow(
              session: today.sessions[i],
              onTap: () => onOpenSession(today.sessions[i]),
            ),
          ],
        ],
        for (final rail in today.rails) ...[
          SizedBox(height: AppSpacing.xl4),
          WorkoutHeroRail(rail: rail, onOpen: onOpenCard),
        ],
      ],
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.onTap});

  final DisciplineSessionItem session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: onTap,
      child: AppCard(
        padding: EdgeInsets.all(AppSpacing.xl),
        borderColor: session.isActive ? colors.primary : null,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.title,
                    style: AppTypography.bodyLargeSemiBold.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    session.metaLabel,
                    style: AppTypography.bodySmallMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (session.isActive)
              const AppStatusChip(label: 'Resume')
            else
              AppGlyph(
                AppIcons.chevronRight,
                size: AppIconSizes.lg,
                color: colors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
