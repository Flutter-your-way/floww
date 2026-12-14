import 'package:flutter/material.dart';

import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/workout_tone_color.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/constants/app_icons.dart';

class PerformanceCard extends StatelessWidget {
  const PerformanceCard({
    super.key,
    required this.performance,
    this.onViewDetails,
  });

  final PerformanceItem performance;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'Performance',
            titleStyle: AppTypography.heading4SemiBold.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < performance.stats.length; i++) ...[
                if (i > 0) SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: _PerformanceStatTile(stat: performance.stats[i]),
                ),
              ],
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          _PersonalRecordsPanel(performance: performance),
          SizedBox(height: AppSpacing.xl),
          PillButton(
            variant: PillButtonVariant.bright,
            height: BrightActionButton.height,
            onPressed: onViewDetails,
            child: const _ViewDetailsLabel(),
          ),
        ],
      ),
    );
  }
}

class _ViewDetailsLabel extends StatelessWidget {
  const _ViewDetailsLabel();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'VIEW WORKOUT DETAILS',
          style: AppTypography.captionSemiBold.copyWith(color: colors.bgWarm),
        ),
        SizedBox(width: AppSpacing.xs),
        AppGlyph(
          AppIcons.arrowRight,
          size: AppIconSizes.sm,
          color: colors.onSurfaceBright,
        ),
      ],
    );
  }
}

class _PerformanceStatTile extends StatelessWidget {
  const _PerformanceStatTile({required this.stat});

  final PerformanceStatItem stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: AppSizes.s32,
          child: Text(
            stat.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmallMedium.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          stat.value,
          style: AppTypography.bodyXLargeBold.copyWith(
            color: stat.tone.resolve(context),
          ),
        ),
      ],
    );
  }
}

class _PersonalRecordsPanel extends StatefulWidget {
  const _PersonalRecordsPanel({required this.performance});

  final PerformanceItem performance;

  @override
  State<_PersonalRecordsPanel> createState() => _PersonalRecordsPanelState();
}

class _PersonalRecordsPanelState extends State<_PersonalRecordsPanel> {
  bool _expanded = false;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final performance = widget.performance;
    final records = performance.records;
    final preview = records.length < performance.previewCount
        ? records.length
        : performance.previewCount;
    final hasMore = records.length > preview;
    final shape = AppShapes.border(
      borderRadius: BorderRadius.circular(AppRadius.lg),
    );

    return Container(
      decoration: AppShapes.decoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderGlow, width: AppSizes.s1),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const _PersonalRecordsHeader(),
            if (records.isEmpty)
              const _PersonalRecordsEmpty()
            else
              for (var i = 0; i < preview; i++)
                _PersonalRecordRow(record: records[i], showDivider: i > 0),
            if (hasMore) ...[
              AppCollapsibleSection(
                visible: _expanded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = preview; i < records.length; i++)
                      _PersonalRecordRow(record: records[i], showDivider: true),
                  ],
                ),
              ),
              _PersonalRecordsToggle(
                label: _expanded
                    ? performance.showLessLabel
                    : performance.showAllLabel,
                expanded: _expanded,
                onTap: _toggle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PersonalRecordsHeader extends StatelessWidget {
  const _PersonalRecordsHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      color: colors.tint,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppGlyph(
            AppIcons.trophy,
            size: AppIconSizes.sm,
            color: colors.primary,
          ),
          SizedBox(width: AppSpacing.sm),
          Text(
            'PERSONAL RECORDS',
            style: AppTypography.captionSemiBold.copyWith(
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalRecordsToggle extends StatelessWidget {
  const _PersonalRecordsToggle({
    required this.label,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: colors.backgroundSurface,
          border: Border(
            top: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: AppTypography.bodySmallSemiBold.copyWith(
                color: colors.primary,
              ),
            ),
            SizedBox(width: AppSpacing.xs),
            AnimatedRotation(
              turns: expanded ? AppMotion.halfTurn : 0,
              duration: AppMotion.expand,
              child: AppGlyph(
                AppIcons.chevronDown,
                size: AppIconSizes.xs,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonalRecordsEmpty extends StatelessWidget {
  const _PersonalRecordsEmpty();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      color: colors.backgroundSurface,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Text(
        'No new PRs this time. Keep pushing.',
        textAlign: TextAlign.center,
        style: AppTypography.bodySmallRegularTight.copyWith(
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _PersonalRecordRow extends StatelessWidget {
  const _PersonalRecordRow({required this.record, required this.showDivider});

  final PersonalRecordItem record;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: colors.backgroundSurface,
        border: showDivider
            ? Border(
                top: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
              )
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              record.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmallMediumTight.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xxs,
            ),
            decoration: AppShapes.decoration(
              color: colors.borderGlow,
              borderRadius: BorderRadius.circular(AppRadius.full),
              side: BorderSide(color: colors.borderGlow, width: AppSizes.s1),
            ),
            child: Text(
              record.improvement,
              style: AppTypography.bodySmallMediumTight.copyWith(
                color: colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
