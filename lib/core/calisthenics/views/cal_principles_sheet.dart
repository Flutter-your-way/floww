import 'package:flutter/material.dart';

import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/calisthenics/widgets/cal_principles_body.dart';
import 'package:floww/config/constants/app_icons.dart';

class CalPrinciplesSheet extends StatelessWidget {
  const CalPrinciplesSheet({
    super.key,
    required this.title,
    required this.subtitle,
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String subtitle,
  }) => showAppFloatingSheet<void>(
    context: context,
    flip: true,
    builder: (_) => CalPrinciplesSheet(title: title, subtitle: subtitle),
  );

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheet(
      child: AppSheetPanel(
        title: title,
        subtitle: subtitle,
        icon: AppIcons.shield,
        onClose: () => Navigator.of(context).maybePop(),
        body: const CalPrinciplesBody(),
        footer: PillButton(
          variant: PillButtonVariant.primary,
          label: 'Got it',
          icon: AppIcons.check,
          onPressed: () {
            HapticManager.success();
            Navigator.of(context).maybePop();
          },
        ),
      ),
    );
  }
}
