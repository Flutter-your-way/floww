import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/profile/models/profile_edit_data.dart';

class ProfileLevelTile extends StatelessWidget {
  const ProfileLevelTile({
    super.key,
    required this.choice,
    required this.level,
    required this.levelCount,
    required this.isSelected,
    required this.onTap,
  });

  final ProfileChoice choice;
  final int level;
  final int levelCount;
  final bool isSelected;
  final VoidCallback onTap;

  void _handleTap() {
    HapticManager.selection();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final description = choice.description;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppMotion.press,
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        decoration: AppShapes.decoration(
          color: isSelected ? colors.bgTinted : colors.backgroundSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: isSelected ? colors.primary : colors.borderSubtle,
            width: AppSizes.s1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileLevelBars(
              level: level,
              count: levelCount,
              isSelected: isSelected,
            ),
            const SizedBox(height: AppSpacing.lg),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.press,
                curve: Curves.easeOut,
                style: AppTypography.bodyMediumSemiBold.copyWith(
                  color: isSelected ? colors.primary : colors.textPrimary,
                ),
                child: Text(choice.label, maxLines: 1),
              ),
            ),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyXSmallRegular.copyWith(
                  color: colors.textSubtle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ProfileLevelBars extends StatelessWidget {
  const ProfileLevelBars({
    super.key,
    required this.level,
    required this.count,
    required this.isSelected,
  });

  final int level;
  final int count;
  final bool isSelected;

  static const List<double> _heights = [
    AppSizes.s8,
    AppSizes.s12,
    AppSizes.s16,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final active = isSelected ? colors.primary : colors.textMuted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < count; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xs),
          AnimatedContainer(
            duration: AppMotion.press,
            curve: Curves.easeOut,
            width: AppSizes.s4,
            height: _heights[index % _heights.length],
            decoration: BoxDecoration(
              color: index <= level ? active : colors.borderMedium,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
        ],
      ],
    );
  }
}
