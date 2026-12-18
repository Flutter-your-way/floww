import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/workout/widgets/active_chip_frame.dart';

class ActiveMetricPill extends StatelessWidget {
  const ActiveMetricPill({
    super.key,
    required this.value,
    this.label,
    this.prefix,
    this.detail,
    this.icon,
  });

  final String value;
  final String? label;
  final String? prefix;
  final String? detail;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = this.icon;
    final prefix = this.prefix;
    final label = this.label;
    final detail = this.detail;
    final textStyle = AppTypography.bodySmallMedium.copyWith(
      color: colors.textSecondary,
    );
    final valueStyle = AppTypography.bodySmallSemiBold.copyWith(
      color: colors.primary,
    );

    return ActiveChipFrame(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppGlyph(icon, size: AppIconSizes.xs, color: colors.textSecondary),
            SizedBox(width: AppSpacing.sm),
          ],
          if (prefix != null) ...[
            Text(prefix, style: textStyle),
            SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            flex: 0,
            child: Text.rich(
              TextSpan(
                style: textStyle,
                children: [
                  TextSpan(text: value, style: valueStyle),
                  if (label != null) TextSpan(text: ' $label'),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (detail != null) ...[
            SizedBox(width: AppSpacing.md),
            _Separator(color: colors.textTertiary),
            SizedBox(width: AppSpacing.md),
            Flexible(
              child: Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.s4,
      height: AppSizes.s4,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
