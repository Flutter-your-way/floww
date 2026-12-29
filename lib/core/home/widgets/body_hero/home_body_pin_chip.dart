import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/home/models/home_body_view_data.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_glass.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_layout.dart';

class HomeBodyPinChip extends StatelessWidget {
  const HomeBodyPinChip({super.key, required this.data, this.onTap});

  final HomeBodyPinData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      label: '${data.label} ${data.value}',
      excludeSemantics: true,
      child: PressScale(
        onTap: onTap,
        child: HomeBodyGlass(
          height: HomeBodyLayout.pinHeight,
          padding: const EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.lg,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppGlyph(data.icon, size: AppIconSizes.sm, glow: false),
              const SizedBox(width: AppSpacing.sm),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.value,
                    maxLines: 1,
                    style: AppTypography.bodySmallBoldTight.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    data.label,
                    maxLines: 1,
                    style: AppTypography.bodyXSmallMedium.copyWith(
                      color: colors.textPrimary.withValues(
                        alpha: AppOpacity.mutedIcon,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
