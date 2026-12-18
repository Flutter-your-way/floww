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
    this.openSourceLabel,
    this.onOpenSource,
  });

  final String title;
  final List<String> tips;
  final String? openSourceLabel;
  final VoidCallback? onOpenSource;

  @override
  Widget build(BuildContext context) {
    final openSourceLabel = this.openSourceLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppBulletCard(title: title, icon: AppIcons.insight, items: tips),
        if (openSourceLabel != null) ...[
          const SizedBox(height: AppSpacing.lg),
          CustomOutlinedButton(text: openSourceLabel, onPressed: onOpenSource),
        ],
      ],
    );
  }
}
