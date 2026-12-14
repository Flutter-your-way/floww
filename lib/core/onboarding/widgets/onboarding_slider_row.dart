import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';

import 'custom_progress_widget.dart';

class OnboardingSliderRow extends StatelessWidget {
  const OnboardingSliderRow({
    super.key,
    required this.title,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.suffixText,
    this.dimmed = false,
    this.onRemove,
  });

  final String title;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final String? suffixText;
  final bool dimmed;
  final VoidCallback? onRemove;

  static const TextStyle _titleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    fontFamily: 'PlusJakartaSans',
  );

  static const TextStyle _suffixStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Color(0xFF919191),
    fontFamily: 'HankenGrotesk',
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _titleStyle,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  valueText,
                  style: _titleStyle.copyWith(
                    color: context.colors.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (suffixText != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(suffixText!, style: _suffixStyle),
                ],
              ],
            ),
            if (onRemove != null) ...[
              const SizedBox(width: AppSpacing.lg),
              CircularHeaderButton(
                icon: AppIcons.close,
                size: AppSizes.s32,
                iconSize: AppIconSizes.xs,
                onPressed: onRemove,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Opacity(
          opacity: dimmed ? AppOpacity.disabled : 1,
          child: CustomPillSlider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
