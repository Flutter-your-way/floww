import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/core/wave/models/wave_plan_preview.dart';

class WavePlanWeekStrip extends StatelessWidget {
  const WavePlanWeekStrip({
    super.key,
    required this.days,
    required this.openIndexes,
    required this.onSelect,
  });

  final List<WavePlanPreviewDay> days;
  final Set<int> openIndexes;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < DateTime.daysPerWeek; index++)
          Expanded(
            child: index < days.length
                ? _StripDay(
                    day: days[index],
                    isOpen: openIndexes.contains(index),
                    onTap: days[index].isRest ? null : () => onSelect(index),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}

class _StripDay extends StatelessWidget {
  const _StripDay({
    required this.day,
    required this.isOpen,
    required this.onTap,
  });

  final WavePlanPreviewDay day;
  final bool isOpen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isRest = day.isRest;

    return Semantics(
      container: true,
      button: !isRest,
      label: '${day.fullDateLabel}, ${day.title}',
      excludeSemantics: true,
      onTap: onTap,
      child: PressScale(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              day.dateLabel,
              maxLines: 1,
              style: AppTypography.bodyXSmallSemiBold.copyWith(
                color: isRest ? colors.textDim : colors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Container(
              width: AppSizes.s36,
              height: AppSizes.s36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isRest
                    ? null
                    : isOpen
                    ? colors.primary
                    : colors.tint,
                border: isRest
                    ? null
                    : Border.all(
                        color: day.isKept
                            ? colors.borderMedium
                            : colors.borderGlow,
                        width: AppSizes.s1,
                      ),
              ),
              child: Text(
                day.dayLabel,
                style: AppTypography.bodyMediumBold.copyWith(
                  color: isRest
                      ? colors.textDim
                      : isOpen
                      ? colors.backgroundPrimary
                      : colors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
