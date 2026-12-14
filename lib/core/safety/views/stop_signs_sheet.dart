import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/safety/data/stop_signs.dart';
import 'package:floww/core/safety/widgets/stop_sign_row.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class StopSignChoice {
  const StopSignChoice._(this.symptom);

  const StopSignChoice.symptom(String symptom) : this._(symptom);

  static const StopSignChoice unwellOnly = StopSignChoice._(null);

  final String? symptom;

  bool get isStopSign => symptom != null;
}

class StopSignsSheet extends StatelessWidget {
  const StopSignsSheet({super.key});

  static const String noneLabel = 'None of these, I just need to stop';

  static Future<StopSignChoice?> show(BuildContext context) =>
      showAppFloatingSheet<StopSignChoice>(
        context: context,
        builder: (_) => const StopSignsSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppFloatingSheet(
      child: AppSheetPanel(
        title: 'Do you feel any of these?',
        icon: AppIcons.warning,
        onClose: () => NavigationService.instance.pop(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tap the one that fits. Your session ends either way.',
              style: AppTypography.bodyMediumMedium.copyWith(
                color: colors.textSubtle,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            for (final symptom in StopSigns.symptoms) ...[
              StopSignRow(
                label: symptom,
                onTap: () => NavigationService.instance.pop(
                  StopSignChoice.symptom(symptom),
                ),
              ),
              const StopSignDivider(),
            ],
            StopSignRow(
              label: noneLabel,
              isMuted: true,
              onTap: () =>
                  NavigationService.instance.pop(StopSignChoice.unwellOnly),
            ),
          ],
        ),
      ),
    );
  }
}
