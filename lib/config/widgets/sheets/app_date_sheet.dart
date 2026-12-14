import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/calendar/app_month_calendar.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class AppDateSheet extends StatefulWidget {
  const AppDateSheet({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.title = defaultTitle,
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Select',
    this.firstActiveYear,
  });

  static const String defaultTitle = 'Select date';

  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    String? title,
    int? firstActiveYear,
  }) {
    return showAppFloatingSheet<DateTime>(
      context: context,
      centered: true,
      builder: (_) => AppDateSheet(
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        title: title ?? defaultTitle,
        firstActiveYear: firstActiveYear,
      ),
    );
  }

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String title;
  final String cancelLabel;
  final String confirmLabel;
  final int? firstActiveYear;

  @override
  State<AppDateSheet> createState() => _AppDateSheetState();
}

class _AppDateSheetState extends State<AppDateSheet> {
  late DateTime _selected = AppDateUtils.dateOnly(widget.initialDate);
  late DateTime _displayedMonth = _selected;

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheet(
      frosted: true,
      alignment: Alignment.center,
      child: AppSheetPanel(
        title: widget.title,
        titleStyle: AppTypography.heading4SemiBold.copyWith(
          color: context.colors.textPrimary,
        ),
        subtitle: AppDateUtils.relativeDay(_selected),
        leading: const AppGlyph(AppIcons.calendar, size: AppIconSizes.xl),
        onClose: () => NavigationService.instance.pop(),
        body: AppMonthCalendar(
          month: _displayedMonth,
          selected: _selected,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          firstActiveYear: widget.firstActiveYear,
          onSelected: (date) => setState(() => _selected = date),
          onMonthChanged: (month) => setState(() => _displayedMonth = month),
        ),
        footer: Row(
          children: [
            Expanded(
              child: PillButton(
                variant: PillButtonVariant.outline,
                label: widget.cancelLabel,
                height: AppSizes.s56,
                labelStyle: AppTypography.labelLargeSemiBold,
                onPressed: () => NavigationService.instance.pop(),
              ),
            ),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: PillButton(
                variant: PillButtonVariant.primary,
                label: widget.confirmLabel,
                height: AppSizes.s56,
                labelStyle: AppTypography.labelLargeSemiBold,
                onPressed: () => NavigationService.instance.pop(_selected),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
