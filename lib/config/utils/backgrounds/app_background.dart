import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/backgrounds/app_background_ambient.dart';
import 'package:floww/config/utils/scroll/top_clamped_scroll_physics.dart';
import 'package:floww/config/widgets/effects/edge_fade_mask.dart';
import 'package:floww/config/widgets/theme/forced_theme_mode.dart';

enum AppBackgroundMode {
  defaultMode,
  flow,
  steady,
  restore;

  static AppBackgroundMode of(AppThemeMode mode) => switch (mode) {
    AppThemeMode.flow => AppBackgroundMode.flow,
    AppThemeMode.steady => AppBackgroundMode.steady,
    AppThemeMode.restore => AppBackgroundMode.restore,
  };

  static AppBackgroundMode active(BuildContext context) =>
      of(ForcedThemeMode.of(context));
}

class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required Widget this.child,
    this.mode = AppBackgroundMode.defaultMode,
    this.isInner = false,
    this.safeAreaTop = true,
    this.scrollable = false,
    this.clampTop = false,
    this.topFadeEnd,
    this.topFadeLength,
  }) : children = null,
       padding = null;

  const AppBackground.list({
    super.key,
    required List<Widget> this.children,
    this.padding,
    this.mode = AppBackgroundMode.defaultMode,
    this.isInner = false,
    this.safeAreaTop = true,
    this.clampTop = false,
  }) : child = null,
       scrollable = true,
       topFadeEnd = null,
       topFadeLength = null;

  final Widget? child;
  final List<Widget>? children;
  final EdgeInsetsGeometry? padding;
  final AppBackgroundMode mode;
  final bool isInner;
  final bool safeAreaTop;
  final bool scrollable;
  final bool clampTop;
  final ValueListenable<double>? topFadeEnd;
  final double? topFadeLength;

  @override
  Widget build(BuildContext context) {
    final layer = _BackgroundLayer(decoration: _decoration, modeKey: _modeKey);
    final ambient = AppBackgroundAmbient.of(context);
    final items = children;

    if (items != null) {
      return _ListBackground(
        layer: layer,
        ambient: ambient,
        safeAreaTop: safeAreaTop,
        padding: padding,
        clampTop: clampTop,
        children: items,
      );
    }

    if (scrollable) {
      return _ScrollableBackground(
        layer: layer,
        ambient: ambient,
        safeAreaTop: safeAreaTop,
        clampTop: clampTop,
        topFadeEnd: topFadeEnd,
        topFadeLength: topFadeLength,
        child: child!,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        layer,
        ?ambient,
        SafeArea(
          top: safeAreaTop,
          bottom: false,
          left: false,
          right: false,
          child: AppBackgroundAmbient(layer: null, child: child!),
        ),
      ],
    );
  }

  String get _modeKey => '${mode.name}_$isInner';

  BoxDecoration get _decoration {
    final tokens = _tokens;
    if (tokens == null) {
      return const BoxDecoration(gradient: AppGradientTokens.defaultBackground);
    }

    return BoxDecoration(
      gradient: isInner ? tokens.innerBackground : tokens.mainBackground,
    );
  }

  AppGradientTokens? get _tokens => switch (mode) {
    AppBackgroundMode.flow => AppGradientTokens.flow,
    AppBackgroundMode.steady => AppGradientTokens.steady,
    AppBackgroundMode.restore => AppGradientTokens.restore,
    AppBackgroundMode.defaultMode => null,
  };
}

class _BackgroundLayer extends StatefulWidget {
  const _BackgroundLayer({required this.decoration, required this.modeKey});

  final BoxDecoration decoration;
  final String modeKey;

  @override
  State<_BackgroundLayer> createState() => _BackgroundLayerState();
}

class _BackgroundLayerState extends State<_BackgroundLayer> {
  late BoxDecoration _decoration = widget.decoration;
  late String _modeKey = widget.modeKey;

  @override
  void didUpdateWidget(covariant _BackgroundLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.modeKey != _modeKey) _resolve();
  }

  Future<void> _resolve() async {
    final decoration = widget.decoration;
    final modeKey = widget.modeKey;
    final image = decoration.image?.image;

    if (image != null) {
      await precacheImage(image, context);
      if (!mounted || widget.modeKey != modeKey) return;
    }

    setState(() {
      _decoration = decoration;
      _modeKey = modeKey;
    });
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedSwitcher(
        duration: AppMotion.modeShift,
        switchInCurve: AppMotion.expandCurve,
        switchOutCurve: AppMotion.collapseCurve,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          fit: StackFit.expand,
          children: [...previousChildren, ?currentChild],
        ),
        child: DecoratedBox(key: ValueKey(_modeKey), decoration: _decoration),
      ),
    );
  }
}

class _ListBackground extends StatefulWidget {
  const _ListBackground({
    required this.layer,
    required this.ambient,
    required this.safeAreaTop,
    required this.padding,
    required this.clampTop,
    required this.children,
  });

  final Widget layer;
  final Widget? ambient;
  final bool safeAreaTop;
  final EdgeInsetsGeometry? padding;
  final bool clampTop;
  final List<Widget> children;

  @override
  State<_ListBackground> createState() => _ListBackgroundState();
}

class _ListBackgroundState extends State<_ListBackground> {
  final ScrollController _controller = ScrollController();

  double get _backgroundShift =>
      _controller.hasClients ? math.max(0.0, _controller.offset) : 0.0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ListenableBuilder(
          listenable: _controller,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, -_backgroundShift),
            child: child,
          ),
          child: widget.layer,
        ),
        ?widget.ambient,
        SafeArea(
          top: widget.safeAreaTop,
          bottom: false,
          left: false,
          right: false,
          child: EdgeFadeMask(
            bottomInset: MediaQuery.viewPaddingOf(context).bottom,
            fadeBottom: true,
            child: AppBackgroundAmbient(
              layer: null,
              child: ListView.builder(
                controller: _controller,
                physics: widget.clampTop
                    ? const TopClampedScrollPhysics()
                    : null,
                padding: widget.padding,
                itemCount: widget.children.length,
                itemBuilder: (context, index) =>
                    _KeptAliveItem(child: widget.children[index]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KeptAliveItem extends StatefulWidget {
  const _KeptAliveItem({required this.child});

  final Widget child;

  @override
  State<_KeptAliveItem> createState() => _KeptAliveItemState();
}

class _KeptAliveItemState extends State<_KeptAliveItem>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

class _ScrollableBackground extends StatefulWidget {
  const _ScrollableBackground({
    required this.layer,
    required this.ambient,
    required this.safeAreaTop,
    required this.clampTop,
    required this.child,
    this.topFadeEnd,
    this.topFadeLength,
  });

  final Widget layer;
  final Widget? ambient;
  final bool safeAreaTop;
  final bool clampTop;
  final Widget child;
  final ValueListenable<double>? topFadeEnd;
  final double? topFadeLength;

  @override
  State<_ScrollableBackground> createState() => _ScrollableBackgroundState();
}

class _ScrollableBackgroundState extends State<_ScrollableBackground> {
  static final ValueListenable<double?> _noFade = ValueNotifier<double?>(null);

  final ScrollController _controller = ScrollController();

  double get _backgroundShift =>
      _controller.hasClients ? math.max(0.0, _controller.offset) : 0.0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ListenableBuilder(
          listenable: _controller,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, -_backgroundShift),
            child: child,
          ),
          child: widget.layer,
        ),
        ?widget.ambient,
        SafeArea(
          top: widget.safeAreaTop,
          bottom: false,
          left: false,
          right: false,
          child: ValueListenableBuilder<double?>(
            valueListenable: widget.topFadeEnd ?? _noFade,
            builder: (context, fadeEnd, child) => EdgeFadeMask(
              bottomInset: MediaQuery.viewPaddingOf(context).bottom,
              fadeBottom: true,
              topFadeEnd: fadeEnd,
              topFadeLength: fadeEnd == null ? null : widget.topFadeLength,
              child: child!,
            ),
            child: AppBackgroundAmbient(
              layer: null,
              child: SingleChildScrollView(
                controller: _controller,
                physics: widget.clampTop
                    ? const TopClampedScrollPhysics()
                    : null,
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
