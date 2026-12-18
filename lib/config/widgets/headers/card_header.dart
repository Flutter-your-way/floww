import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';

class CardHeader extends StatelessWidget {
  const CardHeader({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.iconColor,
    this.iconSize,
    this.titleStyle,
    this.titleTrailing,
    this.trailingText,
    this.trailing,
    this.showChevron = false,
    this.onTap,
  });

  final String title;
  final IconData? icon;
  final Widget? leading;
  final Color? iconColor;
  final double? iconSize;
  final TextStyle? titleStyle;
  final Widget? titleTrailing;
  final String? trailingText;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final leading = this.leading;
    final titleTrailing = this.titleTrailing;
    final trailingText = this.trailingText;
    final trailing = this.trailing;
    final style =
        titleStyle ??
        AppTypography.heading4SemiBold.copyWith(
          color: context.colors.textPrimary,
        );
    final fontSize = style.fontSize ?? AppSizes.s16;
    final lineHeight = MediaQuery.textScalerOf(
      context,
    ).scale(fontSize * (style.height ?? 1));
    final titleRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(title, style: style)),
        if (titleTrailing != null) ...[
          SizedBox(width: AppSpacing.md),
          titleTrailing,
        ],
        if (trailingText != null) ...[
          SizedBox(width: AppSpacing.sm),
          Text(
            trailingText,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ],
    );

    return PressScale(
      onTap: onTap,
      child: Row(
        children: [
          if (leading != null) ...[leading, SizedBox(width: AppSpacing.md)],
          if (trailing != null || showChevron)
            Expanded(
              child: _IconTitle(
                icon: leading == null ? icon : null,
                iconColor: iconColor ?? context.colors.primary,
                iconSize: iconSize ?? AppSizes.s20,
                lineHeight: lineHeight,
                title: titleRow,
              ),
            )
          else
            Flexible(
              child: _IconTitle(
                icon: leading == null ? icon : null,
                iconColor: iconColor ?? context.colors.primary,
                iconSize: iconSize ?? AppSizes.s20,
                lineHeight: lineHeight,
                title: titleRow,
              ),
            ),
          if (trailing != null) ...[SizedBox(width: AppSpacing.md), trailing],
          if (showChevron)
            AppGlyph(
              AppIcons.chevronRight,
              color: context.colors.textSecondary.withValues(
                alpha: AppOpacity.fadedIcon,
              ),
              size: AppIconSizes.sm,
            ),
        ],
      ),
    );
  }
}

class _IconTitle extends StatelessWidget {
  const _IconTitle({
    required this.icon,
    required this.iconColor,
    required this.iconSize,
    required this.lineHeight,
    required this.title,
  });

  final IconData? icon;
  final Color iconColor;
  final double iconSize;
  final double lineHeight;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    if (icon == null) return title;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: lineHeight,
          child: Center(
            child: AppGlyph(icon, color: iconColor, size: iconSize),
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        Flexible(child: title),
      ],
    );
  }
}
