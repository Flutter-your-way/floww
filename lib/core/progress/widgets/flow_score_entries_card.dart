import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/core/progress/widgets/flow_score_entry_row.dart';

class FlowScoreEntriesCard extends StatelessWidget {
  const FlowScoreEntriesCard({
    super.key,
    required this.title,
    required this.entries,
    required this.inactiveLabel,
  });

  final String title;
  final List<FlowScoreEntry> entries;
  final String inactiveLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(title: title, titleStyle: AppTypography.heading4SemiBold),
          for (final entry in entries) ...[
            SizedBox(height: AppSpacing.xl),
            FlowScoreEntryRow(entry: entry, inactiveLabel: inactiveLabel),
          ],
        ],
      ),
    );
  }
}
