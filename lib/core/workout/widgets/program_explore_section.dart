import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/animations/app_pop_reveal.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/create_program_card.dart';
import 'package:floww/core/workout/widgets/program_collection_card.dart';
import 'package:floww/core/workout/widgets/program_section_heading.dart';
import 'package:floww/core/workout/widgets/workout_hero_rail.dart';

class ProgramExploreSection extends StatelessWidget {
  const ProgramExploreSection({
    super.key,
    required this.rails,
    required this.onOpenCard,
    this.collection,
    this.onOpenCollection,
    this.onCreate,
  });

  final List<WorkoutHeroRailItem> rails;
  final ValueChanged<WorkoutHeroCardItem> onOpenCard;
  final ProgramCollectionItem? collection;
  final VoidCallback? onOpenCollection;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final collection = this.collection;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rails.length; i++) ...[
          if (i > 0) SizedBox(height: AppSpacing.xl4),
          AppPopReveal(
            appearOnMount: true,
            child: WorkoutHeroRail(rail: rails[i], onOpen: onOpenCard),
          ),
        ],
        if (collection != null || onCreate != null) ...[
          SizedBox(height: AppSpacing.xl4),
          const ProgramSectionHeading(label: 'Make it yours'),
          SizedBox(height: AppSpacing.lg),
        ],
        if (collection != null) ...[
          ProgramCollectionCard(
            collection: collection,
            onTap: onOpenCollection,
          ),
          SizedBox(height: AppSpacing.lg),
        ],
        if (onCreate != null) CreateProgramCard(onTap: onCreate),
      ],
    );
  }
}
