import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/profile/models/profile_edit_data.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/profile/widgets/profile_choice_row.dart';
import 'package:floww/core/profile/widgets/profile_level_tile.dart';

class ProfileChoiceCard extends StatelessWidget {
  const ProfileChoiceCard({
    super.key,
    required this.group,
    required this.onSelected,
  });

  final ProfileChoiceGroup group;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: group.title,
            titleStyle: AppTypography.heading4SemiBold,
          ),
          const SizedBox(height: AppSpacing.xl),
          ProfileChoiceOptions(group: group, onSelected: onSelected),
        ],
      ),
    );
  }
}

class ProfileChoiceOptions extends StatelessWidget {
  const ProfileChoiceOptions({
    super.key,
    required this.group,
    required this.onSelected,
  });

  final ProfileChoiceGroup group;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final choices = group.choices;

    return switch (group.layout) {
      ProfileChoiceLayout.list => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < choices.length; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.md),
            ProfileChoiceRow(
              choice: choices[index],
              isSelected: choices[index].id == group.selectedId,
              onTap: () => onSelected(choices[index].id),
            ),
          ],
        ],
      ),
      ProfileChoiceLayout.levels => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < choices.length; index++) ...[
              if (index > 0) const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ProfileLevelTile(
                  choice: choices[index],
                  level: index,
                  levelCount: choices.length,
                  isSelected: choices[index].id == group.selectedId,
                  onTap: () => onSelected(choices[index].id),
                ),
              ),
            ],
          ],
        ),
      ),
      ProfileChoiceLayout.chips => Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          for (final choice in choices)
            ProfileChoiceChip(
              choice: choice,
              isSelected: choice.id == group.selectedId,
              onTap: () => onSelected(choice.id),
            ),
        ],
      ),
    };
  }
}

class ProfileChoiceChip extends StatelessWidget {
  const ProfileChoiceChip({
    super.key,
    required this.choice,
    required this.isSelected,
    required this.onTap,
  });

  final ProfileChoice choice;
  final bool isSelected;
  final VoidCallback onTap;

  void _handleTap() {
    HapticManager.selection();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = choice.icon;
    final foreground = isSelected ? colors.primary : colors.textPrimary;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppMotion.press,
        curve: Curves.easeOut,
        height: AppSizes.s44,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: AppShapes.decoration(
          color: isSelected ? colors.bgTinted : colors.backgroundSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: isSelected ? colors.primary : colors.borderSubtle,
            width: AppSizes.s1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              AppGlyph(
                icon,
                size: AppIconSizes.md,
                color: isSelected ? colors.primary : colors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            AnimatedDefaultTextStyle(
              duration: AppMotion.press,
              curve: Curves.easeOut,
              style: AppTypography.labelMediumSemiBold.copyWith(
                color: foreground,
              ),
              child: Text(choice.label),
            ),
          ],
        ),
      ),
    );
  }
}
