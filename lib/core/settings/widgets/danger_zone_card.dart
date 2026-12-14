import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/cards/app_icon_tile.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/placeholders/app_spinner.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class DangerZoneCard extends StatelessWidget {
  const DangerZoneCard({
    super.key,
    required this.title,
    required this.actionTitle,
    required this.actionSubtitle,
    this.onDelete,
    this.isLoading = false,
  });

  final String title;
  final String actionTitle;
  final String actionSubtitle;
  final VoidCallback? onDelete;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(title: title, titleStyle: AppTypography.heading4),
          SizedBox(height: AppSpacing.xl),
          PressScale(
            onTap: onDelete,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              decoration: AppShapes.decoration(
                color: colors.destructiveTint,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                side: BorderSide(
                  color: colors.destructiveOutline,
                  width: AppSizes.s1,
                ),
              ),
              child: Row(
                children: [
                  AppIconTile(
                    icon: AppIcons.trash,
                    backgroundColor: colors.destructiveTint,
                    borderColor: colors.destructiveOutline,
                    iconColor: colors.destructiveBorder,
                  ),
                  SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          actionTitle,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyLargeSemiBoldTall.copyWith(
                            color: colors.destructiveBorder,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xxs),
                        Text(
                          actionSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMediumMedium.copyWith(
                            color: colors.textSubtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  if (isLoading)
                    AppSpinner(
                      size: AppSizes.s20,
                      color: colors.destructiveBorder,
                    )
                  else
                    AppGlyph(
                      AppIcons.chevronRight,
                      size: AppIconSizes.md,
                      color: colors.destructiveBorder,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
