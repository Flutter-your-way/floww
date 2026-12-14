import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class AppSheetPanel extends StatelessWidget {
  const AppSheetPanel({
    super.key,
    required this.title,
    required this.body,
    this.footer,
    this.subtitle,
    this.eyebrow,
    this.isProminent = false,
    this.icon,
    this.leading,
    this.titleContent,
    this.onClose,
    this.titleStyle,
    this.closeButtonSize = AppSizes.s28,
    this.closeIconSize = AppIconSizes.sm,
  });

  final String title;
  final TextStyle? titleStyle;
  final String? subtitle;
  final String? eyebrow;
  final bool isProminent;
  final IconData? icon;
  final Widget? leading;
  final Widget? titleContent;
  final Widget body;
  final Widget? footer;
  final VoidCallback? onClose;
  final double closeButtonSize;
  final double closeIconSize;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final footer = this.footer;
    final icon = this.icon;
    final leading = this.leading;
    final titleContent = this.titleContent;
    final eyebrow = this.eyebrow;
    final titleText = Text(
      title,
      style:
          titleStyle ??
          context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
    final closeButton = CircularHeaderButton(
      icon: AppIcons.close,
      size: closeButtonSize,
      iconSize: closeIconSize,
      backgroundColor: context.colors.backgroundPrimary,
      onPressed: onClose,
    );
    final header = Row(
      children: [
        if (leading != null) ...[
          leading,
          SizedBox(width: AppSpacing.lg),
        ] else if (icon != null) ...[
          _SheetTitleBadge(icon: icon),
          SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child:
              titleContent ??
              (eyebrow == null
                  ? titleText
                  : _SheetEyebrowTitle(eyebrow: eyebrow, title: titleText)),
        ),
        SizedBox(width: AppSpacing.md),
        closeButton,
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: AppSpacing.xl2),
          header,
          if (subtitle != null && titleContent == null) ...[
            SizedBox(height: isProminent ? AppSpacing.lg : AppSpacing.xxs),
            Text(
              subtitle,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
          SizedBox(height: isProminent ? AppSpacing.lg : AppSpacing.xl),
          Flexible(child: SingleChildScrollView(child: body)),
          if (footer != null) ...[SizedBox(height: AppSpacing.xl), footer],
          SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _SheetEyebrowTitle extends StatelessWidget {
  const _SheetEyebrowTitle({required this.eyebrow, required this.title});

  final String eyebrow;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colors.primary,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        title,
      ],
    );
  }
}

class _SheetTitleBadge extends StatelessWidget {
  const _SheetTitleBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.s24,
      height: AppSizes.s24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.primary,
        shape: BoxShape.circle,
      ),
      child: AppGlyph(
        icon,
        size: AppIconSizes.sm,
        color: context.colors.backgroundPrimary,
      ),
    );
  }
}
