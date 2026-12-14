import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/dates/date_change_direction.dart';
import 'package:floww/config/widgets/headers/date_selector_pill.dart';
import 'package:floww/config/widgets/headers/screen_title.dart';

class ScreenDateHeader extends StatelessWidget {
  const ScreenDateHeader({
    super.key,
    required this.titlePrefix,
    required this.title,
    required this.dateLabel,
    this.direction = DateChangeDirection.forward,
    this.onPreviousDay,
    this.onNextDay,
    this.onPickDate,
    this.showDateSelector = true,
    this.titleSlot,
  });

  final String titlePrefix;
  final String title;
  final String dateLabel;
  final DateChangeDirection direction;
  final VoidCallback? onPreviousDay;
  final VoidCallback? onNextDay;
  final VoidCallback? onPickDate;
  final bool showDateSelector;
  final Widget? titleSlot;

  @override
  Widget build(BuildContext context) {
    final dateSelector = AnimatedSwitcher(
      duration: AppMotion.expand,
      switchInCurve: AppMotion.expandCurve,
      switchOutCurve: AppMotion.collapseCurve,
      child: showDateSelector
          ? Padding(
              padding: EdgeInsets.only(left: AppSpacing.lg),
              child: DateSelectorPill(
                label: dateLabel,
                direction: direction,
                onPrevious: onPreviousDay,
                onNext: onNextDay,
                onTapDate: onPickDate,
              ),
            )
          : const SizedBox.shrink(),
    );
    final slot = titleSlot;

    if (slot == null) {
      return Row(
        children: [
          Expanded(
            child: ScreenTitle(
              eyebrow: titlePrefix,
              title: title,
              eyebrowDirection: direction,
            ),
          ),
          dateSelector,
        ],
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.s44),
      child: Row(
        children: [
          Expanded(child: slot),
          dateSelector,
        ],
      ),
    );
  }
}
