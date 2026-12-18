import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/effects/edge_fade_mask.dart';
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
    this.clampScroll = false,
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
  final bool clampScroll;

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
          Flexible(
            child: _SheetScrollBody(
              clamp: clampScroll,
              topGap: isProminent ? AppSpacing.lg : AppSpacing.xl,
              bottomGap: footer != null ? AppSpacing.xl : 0,
              child: body,
            ),
          ),
          ?footer,
          SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _SheetScrollBody extends StatefulWidget {
  const _SheetScrollBody({
    required this.clamp,
    required this.topGap,
    required this.bottomGap,
    required this.child,
  });

  final bool clamp;
  final double topGap;
  final double bottomGap;
  final Widget child;

  @override
  State<_SheetScrollBody> createState() => _SheetScrollBodyState();
}

class _SheetScrollBodyState extends State<_SheetScrollBody> {
  static const double _fadeLength = AppSizes.s20;

  final ValueNotifier<(double, double)> _fade = ValueNotifier((0, 0));

  void _sync(ScrollMetrics metrics) {
    _fade.value = (
      (metrics.pixels / _fadeLength).clamp(0.0, 1.0),
      (metrics.extentAfter / _fadeLength).clamp(0.0, 1.0),
    );
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0) _sync(notification.metrics);
    return false;
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0) _sync(notification.metrics);
    return false;
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      physics: widget.clamp ? const ClampingScrollPhysics() : null,
      padding: EdgeInsets.only(top: widget.topGap, bottom: widget.bottomGap),
      child: RepaintBoundary(child: widget.child),
    );

    return ValueListenableBuilder<(double, double)>(
      valueListenable: _fade,
      builder: (context, fade, child) {
        final (top, bottom) = fade;
        return EdgeFadeMask(
          topFadeEnd: top * _fadeLength,
          topFadeLength: top * _fadeLength,
          fadeBottom: bottom > 0,
          bottomFadeLength: bottom * _fadeLength,
          child: child!,
        );
      },
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.clamp
              ? ScrollConfiguration(
                  behavior: ScrollConfiguration.of(
                    context,
                  ).copyWith(overscroll: false),
                  child: scrollView,
                )
              : scrollView,
        ),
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
    return AppGlyph(icon, size: AppIconSizes.md);
  }
}
