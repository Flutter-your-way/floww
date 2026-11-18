import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_bullet_card.dart';
import 'package:floww/config/widgets/cards/tip_card.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/core/calisthenics/models/cal_guide.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/widgets/cal_gate_input_row.dart';

class CalGuideSection extends StatelessWidget {
  const CalGuideSection({
    super.key,
    required this.guide,
    required this.readinessValues,
    required this.verdict,
    required this.onReadiness,
  });

  final CalGuide guide;
  final List<double> readinessValues;
  final String verdict;
  final void Function(int index, double value) onReadiness;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(label: guide.title),
        SizedBox(height: AppSpacing.md),
        Text(
          guide.intro,
          style: AppTypography.bodySmallRegularTight.copyWith(
            color: colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        AppBulletCard(
          title: 'Overview',
          icon: Icons.info_outline_rounded,
          items: [
            for (final pair in guide.overview) '${pair.title}: ${pair.text}',
          ],
        ),
        SizedBox(height: AppSpacing.xl),
        const SectionLabel(label: 'Readiness check'),
        SizedBox(height: AppSpacing.md),
        for (var index = 0; index < guide.readiness.length; index++) ...[
          CalGateInputRow(
            gate: CalGateInputItem(
              id: '$index',
              name:
                  '${guide.readiness[index].name} · ${guide.readiness[index].why}',
              unit: guide.readiness[index].unit,
              max: guide.readiness[index].minimum * 3,
              gate: guide.readiness[index].minimum,
              value: readinessValues[index],
            ),
            onChanged: (value) => onReadiness(index, value),
          ),
          SizedBox(height: AppSpacing.md),
        ],
        TipCard.inline(
          title: verdict,
          message: guide.readinessNote,
          icon: Icons.fact_check_outlined,
        ),
        SizedBox(height: AppSpacing.lg),
        AppBulletCard(
          title: 'Progression ladder',
          icon: Icons.stairs_outlined,
          items: [
            for (final stage in guide.ladder)
              'Stage ${stage.stage} (${stage.level}) ${stage.name}: '
                  '${stage.prescription}, rest ${stage.rest} s, '
                  '${stage.weeks} wk. Advance when ${stage.advanceWhen}. '
                  '${stage.cues.replaceAll('\n', ' · ')}',
          ],
          footnote: guide.ladderNote,
        ),
        for (final session in guide.microcycle) ...[
          SizedBox(height: AppSpacing.lg),
          AppBulletCard(
            title: session.title,
            icon: Icons.calendar_view_week_rounded,
            items: [
              for (final item in session.items)
                '${item.name}: ${item.prescription}, rest ${item.rest} s · '
                    '${item.note}',
            ],
          ),
        ],
        SizedBox(height: AppSpacing.lg),
        AppBulletCard(
          title: '12-week wave for your current stage',
          icon: Icons.waves_rounded,
          items: [
            for (final week in guide.wave)
              '${week.label}: ${week.sets} × ${week.seconds} s = '
                  '${week.totalSeconds} s · ${week.effort}'
                  '${week.note.isEmpty ? '' : ' · ${week.note}'}',
          ],
          footnote: guide.waveNote,
        ),
        SizedBox(height: AppSpacing.lg),
        AppBulletCard(
          title: 'Support strength & mobility',
          icon: Icons.fitness_center_rounded,
          items: [
            for (final row in guide.support)
              '${row.first}: ${row.second} · ${row.third}',
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        AppBulletCard(
          title: 'Troubleshooting',
          icon: Icons.build_outlined,
          items: [
            for (final row in guide.troubleshooting)
              '${row.first} (${row.second}): ${row.third}',
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        AppBulletCard(
          title: 'Safety & stop rules',
          icon: Icons.health_and_safety_outlined,
          items: guide.safety,
        ),
        SizedBox(height: AppSpacing.lg),
        AppBulletCard(
          title: 'FAQ',
          icon: Icons.help_outline_rounded,
          items: [for (final pair in guide.faq) '${pair.title} ${pair.text}'],
        ),
      ],
    );
  }
}
