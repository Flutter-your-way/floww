import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';
import 'package:floww/core/workout/widgets/workout_chip.dart';

class LibraryGuideRail<T> extends StatelessWidget {
  const LibraryGuideRail({
    super.key,
    required this.items,
    required this.onOpen,
    this.label,
  });

  final List<LibraryGuideItem<T>> items;
  final ValueChanged<T> onOpen;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          SectionLabel(label: label),
          SizedBox(height: AppSpacing.md),
        ],
        _GuideStrip<T>(items: items, onOpen: onOpen),
      ],
    );
  }
}

class _GuideStrip<T> extends StatelessWidget {
  const _GuideStrip({required this.items, required this.onOpen});

  final List<LibraryGuideItem<T>> items;
  final ValueChanged<T> onOpen;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(width: AppSpacing.lg),
              _GuideCard<T>(
                item: items[i],
                onTap: () => onOpen(items[i].value),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GuideCard<T> extends StatelessWidget {
  const _GuideCard({required this.item, required this.onTap});

  final LibraryGuideItem<T> item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badge = item.badge;
    final accent = item.isAlert ? colors.warning : colors.primary;

    return PressScale(
      onTap: onTap,
      child: SizedBox(
        width: AppSizes.s160,
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          radius: AppRadius.lg,
          borderColor: item.isAlert ? colors.warning : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: AppSizes.s40,
                    height: AppSizes.s40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.bgTinted,
                      border: Border.all(color: accent, width: AppSizes.s1),
                    ),
                    child: AppGlyph(item.icon, size: AppIconSizes.sm),
                  ),
                  const Spacer(),
                  if (badge != null)
                    WorkoutChip(
                      label: badge,
                      tone: item.isAlert
                          ? WorkoutChipTone.alert
                          : WorkoutChipTone.accent,
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMediumSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyXSmallRegular.copyWith(
                  color: item.isAlert ? colors.warning : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
