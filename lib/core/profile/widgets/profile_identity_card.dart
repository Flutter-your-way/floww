import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/chips/app_status_chip.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/profile/models/profile_view_data.dart';
import 'package:floww/core/profile/widgets/profile_avatar_image.dart';
import 'package:floww/core/profile/widgets/profile_premium_crown.dart';

class ProfileIdentityCard extends StatelessWidget {
  const ProfileIdentityCard({
    super.key,
    required this.summary,
    required this.badgeLabel,
    this.onAvatarTap,
    this.onTap,
  });

  final ProfileSummary summary;
  final String badgeLabel;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final email = summary.email;

    return PressScale(
      onTap: onTap,
      child: AppCard(
        variant: summary.isPremium ? AppCardVariant.glow : AppCardVariant.plain,
        borderColor: summary.isPremium ? colors.borderGlow : null,
        child: Row(
          children: [
            PressScale(
              onTap: summary.avatarUrl == null ? null : onAvatarTap,
              child: ProfileAvatarImage(
                initial: summary.initial,
                imageUrl: summary.avatarUrl,
                size: AppSizes.s64,
                radius: AppRadius.lg,
              ),
            ),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.name,
                    softWrap: true,
                    style: AppTypography.heading3SmallBold,
                  ),
                  if (email != null) ...[
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmallRegularTight.copyWith(
                        color: colors.textSubtle,
                      ),
                    ),
                  ],
                  SizedBox(height: AppSpacing.sm),
                  if (summary.tags.isEmpty)
                    Text(
                      summary.subtitle,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmallRegularTight.copyWith(
                        color: colors.textSubtle,
                      ),
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final tag in summary.tags)
                          AppStatusChip(
                            label: tag,
                            variant: AppStatusChipVariant.outlined,
                            height: AppSizes.s20,
                            horizontalPadding: AppSpacing.sm,
                            labelStyle: AppTypography.bodyXSmallSemiBold,
                          ),
                      ],
                    ),
                ],
              ),
            ),
            if (summary.isPremium) ...[
              SizedBox(width: AppSpacing.lg),
              ProfilePremiumCrown(semanticLabel: badgeLabel),
            ],
            if (onTap != null) ...[
              SizedBox(width: AppSpacing.md),
              AppGlyph(
                AppIcons.chevronRight,
                size: AppIconSizes.xs,
                color: colors.textMuted.withValues(alpha: AppOpacity.fadedIcon),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
