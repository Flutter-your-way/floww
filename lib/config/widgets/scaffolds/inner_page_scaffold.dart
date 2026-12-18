import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/widgets/effects/bottom_action_scrim.dart';
import 'package:floww/config/widgets/effects/header_blur_band.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/layout/fill_width_fit.dart';
import 'package:floww/config/widgets/layout/measure_size.dart';
import 'package:flutter/material.dart';

class InnerPageScaffold extends StatefulWidget {
  const InnerPageScaffold({
    super.key,
    required this.title,
    required this.onBack,
    required this.children,
    this.onMore,
    this.footer,
    this.opaqueFooter = false,
    this.footerBottomSpacing = AppSpacing.xl,
    this.topSpacing = AppSpacing.xl3,
    this.scrollable = true,
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> children;
  final VoidCallback? onMore;
  final Widget? footer;
  final bool opaqueFooter;
  final double footerBottomSpacing;
  final double topSpacing;
  final bool scrollable;

  @override
  State<InnerPageScaffold> createState() => _InnerPageScaffoldState();
}

class _InnerPageScaffoldState extends State<InnerPageScaffold> {
  static const _dividerFadeDuration = Duration(milliseconds: 180);

  final ScrollController _controller = ScrollController();
  final ValueNotifier<bool> _isScrolled = ValueNotifier<bool>(false);
  double _footerHeight = AppSizes.s72;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    _isScrolled.value = _controller.offset > AppSpacing.md;
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    _isScrolled.dispose();
    super.dispose();
  }

  void _onFooterSize(Size size) {
    final height = size.height < AppSizes.s72 ? AppSizes.s72 : size.height;
    if (!mounted || height == _footerHeight) return;
    setState(() => _footerHeight = height);
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = context.sizes.screenHorizontalPadding;
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final footer = widget.footer;
    final footerExtent = footer == null
        ? AppSpacing.xl3
        : _footerHeight + AppSpacing.xl3;
    final scrimExtra = widget.opaqueFooter
        ? context.sizes.bottomScrimExtra + AppSpacing.xl3
        : context.sizes.bottomScrimExtra;

    final contentPadding = EdgeInsets.only(
      top: viewPadding.top + kToolbarHeight + widget.topSpacing,
      bottom: viewPadding.bottom + footerExtent,
      left: horizontalPadding,
      right: horizontalPadding,
    );

    return Scaffold(
      backgroundColor: context.colors.backgroundPrimary,
      body: AppBackground(
        mode: AppBackgroundMode.active(context),
        isInner: true,
        safeAreaTop: false,
        scrollable: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: widget.scrollable
                  ? ListView.builder(
                      controller: _controller,
                      padding: contentPadding,
                      itemCount: widget.children.length,
                      itemBuilder: (context, index) => widget.children[index],
                    )
                  : Padding(
                      padding: contentPadding,
                      child: _FitToSpace(children: widget.children),
                    ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: HeaderBlurBand.heightOf(context),
              child: const HeaderBlurBand(),
            ),
            Positioned(
              top:
                  HeaderBlurBand.heightOf(context) +
                  context.sizes.topDividerOffset,
              left: 0,
              right: 0,
              child: ValueListenableBuilder<bool>(
                valueListenable: _isScrolled,
                builder: (context, isScrolled, child) => AnimatedOpacity(
                  duration: _dividerFadeDuration,
                  opacity: isScrolled ? 1 : 0,
                  child: child,
                ),
                child: Divider(
                  height: AppSizes.s1,
                  thickness: AppSizes.s1,
                  color: context.colors.borderSubtle,
                ),
              ),
            ),
            Positioned(
              top: viewPadding.top,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: CustomHeader(
                  title: widget.title,
                  onBackPressed: widget.onBack,
                  onMorePressed: widget.onMore,
                ),
              ),
            ),
            if (footer != null) ...[
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: BottomActionScrim(
                  height: viewPadding.bottom + _footerHeight + scrimExtra,
                  gradient: widget.opaqueFooter
                      ? context.gradients.bottomFade
                      : null,
                ),
              ),
              Positioned(
                left: horizontalPadding,
                right: horizontalPadding,
                bottom: viewPadding.bottom + widget.footerBottomSpacing,
                child: MeasureSize(onChange: _onFooterSize, child: footer),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FitToSpace extends StatelessWidget {
  const _FitToSpace({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return FillWidthFit(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
