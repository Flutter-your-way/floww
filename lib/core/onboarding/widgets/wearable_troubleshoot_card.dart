import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_outlined_button.dart';
import 'package:floww/config/widgets/cards/app_bullet_card.dart';

class WearableTroubleshootCard extends StatelessWidget {
  const WearableTroubleshootCard({
    super.key,
    required this.title,
    required this.tips,
    required this.checkAgainLabel,
    required this.isChecking,
    required this.onCheckAgain,
    this.openSourceLabel,
    this.onOpenSource,
  });

  final String title;
  final List<String> tips;
  final String checkAgainLabel;
  final bool isChecking;
  final VoidCallback onCheckAgain;
  final String? openSourceLabel;
  final VoidCallback? onOpenSource;

  @override
  Widget build(BuildContext context) {
    final openSourceLabel = this.openSourceLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppBulletCard(title: title, icon: AppIcons.insight, items: tips),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            if (openSourceLabel != null) ...[
              Expanded(
                child: CustomOutlinedButton(
                  text: openSourceLabel,
                  onPressed: onOpenSource,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
            ],
            Expanded(
              child: CustomOutlinedButton(
                text: checkAgainLabel,
                isLoading: isChecking,
                onPressed: onCheckAgain,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
