import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/cards/app_bullet_card.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/yoga/models/yoga_course_view_data.dart';
import 'package:floww/core/yoga/widgets/yoga_timeline_card.dart';

class YogaSuryaSheet extends StatelessWidget {
  const YogaSuryaSheet({
    super.key,
    required this.intro,
    required this.steps,
    required this.pacing,
  });

  final String intro;
  final List<YogaTimelineItem> steps;
  final List<String> pacing;

  static Future<void> show({
    required BuildContext context,
    required String intro,
    required List<YogaTimelineItem> steps,
    required List<String> pacing,
  }) {
    HapticManager.light();
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) =>
          YogaSuryaSheet(intro: intro, steps: steps, pacing: pacing),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheet(
      child: AppSheetPanel(
        title: 'Surya Namaskar',
        subtitle: 'Gentle version',
        icon: AppIcons.sunlight,
        onClose: () => Navigator.of(context).maybePop(),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              intro,
              style: AppTypography.bodySmallRegularTight.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            YogaTimelineCard(items: steps),
            SizedBox(height: AppSpacing.lg),
            AppBulletCard(
              title: 'Pacing',
              icon: AppIcons.respRate,
              items: pacing,
            ),
          ],
        ),
      ),
    );
  }
}
