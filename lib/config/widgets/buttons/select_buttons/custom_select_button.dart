import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class CustomSelectButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;
  final double? width;
  final double horizontalPadding;
  final IconData? trailingIcon;

  static const double height = 45;
  static const double borderWidth = 1;
  static TextStyle get textStyle => AppTypography.bodyMediumMedium;

  const CustomSelectButton({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
    this.width,
    this.horizontalPadding = AppSpacing.xl3,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = context.colors;

    final borderColor = isSelected
        ? themeColors.primary
        : const Color(0xFF181818);
    final textColor = isSelected ? themeColors.primary : Colors.white;

    final backgroundColor = isSelected
        ? Color.alphaBlend(
            themeColors.primary.withValues(alpha: 0.08),
            const Color(0xFF1F1F1F),
          )
        : const Color(0xFF1F1F1F);

    final trailingIcon = this.trailingIcon;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: width,
        height: height,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        decoration: AppShapes.decoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                style: textStyle.copyWith(color: textColor),
                child: Text(
                  text,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: AppSpacing.sm),
              AppGlyph(
                trailingIcon,
                size: AppIconSizes.xs,
                color: textColor,
                monochrome: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
