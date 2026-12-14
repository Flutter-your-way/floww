import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/config/widgets/wave/wave_streaming_text.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/config/constants/app_icons.dart';

class HabitNudgeCard extends StatelessWidget {
  const HabitNudgeCard({super.key, required this.item, this.onDismiss});

  final HabitNudgeItem item;
  final VoidCallback? onDismiss;

  void _dismiss() {
    HapticManager.selection();
    onDismiss?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      key: ValueKey(item.key),
      variant: item.isCelebration
          ? AppCardVariant.accentOutline
          : AppCardVariant.innerGlow,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const WaveAvatarBadge(size: AppSizes.s36, contained: true),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: AppTypography.labelSmallSemiBold.copyWith(
                    color: colors.primaryAlt,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(item.title, style: AppTypography.labelMediumSemiBold),
                SizedBox(height: AppSpacing.sm),
                WaveStreamingText(
                  text: item.message,
                  animate: true,
                  style: AppTypography.bodySmallRegularTight.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onDismiss != null) ...[
            SizedBox(width: AppSpacing.md),
            CircularHeaderButton(
              icon: AppIcons.close,
              size: AppSizes.s32,
              iconSize: AppIconSizes.sm,
              backgroundColor: colors.backgroundSurface,
              onPressed: _dismiss,
            ),
          ],
        ],
      ),
    );
  }
}
