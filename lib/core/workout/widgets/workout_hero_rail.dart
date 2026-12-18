import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/widgets/program_section_heading.dart';
import 'package:floww/core/workout/widgets/workout_hero_card.dart';

class WorkoutHeroRail extends StatelessWidget {
  const WorkoutHeroRail({super.key, required this.rail, required this.onOpen});

  static const double _tallWidthRatio = 0.62;
  static const double _tallAspect = 0.76;
  static const double _wideWidthRatio = 0.8;
  static const double _wideAspect = 1.45;

  final WorkoutHeroRailItem rail;
  final ValueChanged<WorkoutHeroCardItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gutter = context.sizes.screenHorizontalPadding;
    final isTall = rail.style == WorkoutHeroRailStyle.tall;
    final isSingle = rail.cards.length == 1;
    final cardWidth = isSingle
        ? screenWidth - gutter * 2
        : screenWidth * (isTall ? _tallWidthRatio : _wideWidthRatio);
    final cardHeight = isSingle && isTall
        ? cardWidth / _wideAspect
        : cardWidth / (isTall ? _tallAspect : _wideAspect);
    final subtitle = rail.subtitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProgramSectionHeading(label: rail.title),
        if (subtitle != null) ...[
          SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: AppTypography.bodySmallMedium.copyWith(
              color: colors.textTertiary,
            ),
          ),
        ],
        SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: cardHeight,
          child: OverflowBox(
            minWidth: screenWidth,
            maxWidth: screenWidth,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: gutter),
              itemCount: rail.cards.length,
              separatorBuilder: (_, _) => SizedBox(width: AppSpacing.lg),
              itemBuilder: (context, index) {
                final card = rail.cards[index];
                return SizedBox(
                  width: cardWidth,
                  child: WorkoutHeroCard(
                    card: card,
                    subtitleLines: isTall && !isSingle ? 2 : 1,
                    onTap: () {
                      HapticManager.light();
                      onOpen(card);
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
