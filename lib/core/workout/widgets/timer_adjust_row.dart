import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';

class TimerAdjustRow extends StatelessWidget {
  const TimerAdjustRow({
    super.key,
    required this.label,
    required this.canShorten,
    required this.onAdjust,
  });

  static const double _buttonSize = AppSizes.s40;

  final String label;
  final bool canShorten;
  final ValueChanged<int> onAdjust;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        CircularHeaderButton(
          icon: AppIcons.minus,
          size: _buttonSize,
          iconColor: colors.textSecondary,
          backgroundColor: colors.surfaceTranslucent,
          borderColor: colors.borderMedium,
          onPressed: canShorten ? () => onAdjust(-1) : null,
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmallMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        CircularHeaderButton(
          icon: AppIcons.plus,
          size: _buttonSize,
          iconColor: colors.textSecondary,
          backgroundColor: colors.surfaceTranslucent,
          borderColor: colors.borderMedium,
          onPressed: () => onAdjust(1),
        ),
      ],
    );
  }
}
