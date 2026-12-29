import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/nutrition/widgets/food_photo.dart';

class LoggedFoodRow extends StatelessWidget {
  const LoggedFoodRow({
    super.key,
    required this.name,
    required this.detailLabel,
    required this.macrosLabel,
    required this.caloriesLabel,
    required this.onTap,
    required this.onRemove,
  });

  final String name;
  final String detailLabel;
  final String macrosLabel;
  final String caloriesLabel;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final captionStyle = context.textTheme.labelSmall?.copyWith(
      color: colors.textSecondary,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              hint: 'Shows the details',
              child: PressScale(
                haptic: true,
                onTap: onTap,
                child: Row(
                  children: [
                    FoodPhoto(name: name),
                    SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: context.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xxs),
                          Text(detailLabel, style: captionStyle),
                          Text(macrosLabel, style: captionStyle),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Text(
                      caloriesLabel,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colors.accentOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.xs),
          Semantics(
            button: true,
            label: 'Remove $name',
            child: PressScale(
              haptic: true,
              onTap: onRemove,
              child: SizedBox.square(
                dimension: AppSizes.s40,
                child: Center(
                  child: AppGlyph(AppIcons.trash, size: AppIconSizes.md),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
