import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WorkoutEmptyStateCard extends StatelessWidget {
  const WorkoutEmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.iconAsset,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? iconAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      variant: AppCardVariant.glow,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (iconAsset case final asset?)
            SvgPicture.asset(
              asset,
              width: AppSizes.s32,
              height: AppSizes.s32,
              colorFilter: ColorFilter.mode(
                context.colors.textMuted,
                BlendMode.srcIn,
              ),
            )
          else
            AppGlyph(
              icon,
              color: context.colors.textMuted,
              size: AppIconSizes.lg,
            ),
          SizedBox(height: AppSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.heading4SemiBold.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          if (actionLabel case final label?) ...[
            SizedBox(height: AppSpacing.xl),
            BrightActionButton(label: label, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
