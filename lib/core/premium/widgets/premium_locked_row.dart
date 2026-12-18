import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class PremiumLockedRow extends StatelessWidget {
  const PremiumLockedRow({super.key, required this.capability, this.label});

  static const String ctaLabel = 'Unlock';

  final PremiumCapability capability;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: context.read<PremiumAccessProvider>().openUpgrade,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: AppShapes.decoration(
          color: colors.backgroundPrimary,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: colors.borderGlow, width: AppSizes.s1),
        ),
        child: Row(
          children: [
            AppGlyph(
              AppIcons.lock,
              size: AppIconSizes.md,
              color: colors.primary,
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label ?? capability.lockTitle,
                  maxLines: 1,
                  style: AppTypography.labelMediumSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            PillButton(
              onPressed: context.read<PremiumAccessProvider>().openUpgrade,
              label: ctaLabel,
              height: AppSizes.s32,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              labelStyle: AppTypography.labelSmallSemiBold,
            ),
          ],
        ),
      ),
    );
  }
}
