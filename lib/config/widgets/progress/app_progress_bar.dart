import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_shapes.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.progress,
    this.trackColor,
    this.height = AppSizes.s6,
    this.glowColor,
    this.gradient,
    this.animated = false,
    this.animationDelay = Duration.zero,
    this.glow = true,
    this.smooth = false,
    this.flush = false,
  });

  final double progress;
  final Color? trackColor;
  final double height;
  final Color? glowColor;
  final LinearGradient? gradient;
  final bool animated;
  final Duration animationDelay;
  final bool glow;
  final bool smooth;
  final bool flush;

  static List<BoxShadow> glowOf(Color color, double height) => [
    BoxShadow(
      color: color.withValues(alpha: AppOpacity.barGlow),
      blurRadius: math.max(
        AppGlass.barGlowBlur,
        height * AppGlass.barGlowHeightRatio,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (smooth) {
      return _SmoothProgressBar(
        progress: progress.clamp(0.0, 1.0),
        trackColor: trackColor,
        height: height,
        glowColor: glowColor,
        gradient: gradient,
        glow: glow,
        flush: flush,
      );
    }

    if (animated) {
      return _AnimatedProgressBar(
        progress: progress.clamp(0.0, 1.0),
        delay: animationDelay,
        trackColor: trackColor,
        height: height,
        glowColor: glowColor,
        gradient: gradient,
        glow: glow,
        flush: flush,
      );
    }

    final cap = Radius.circular(AppRadius.full);
    final trackRadius = flush ? BorderRadius.zero : BorderRadius.all(cap);
    final fillRadius = flush
        ? BorderRadius.horizontal(right: cap)
        : BorderRadius.all(cap);
    final fill = gradient ?? context.gradients.progressFill;
    final fraction = progress.clamp(0.0, 1.0);

    return Container(
      height: height,
      alignment: Alignment.centerLeft,
      decoration: AppShapes.decoration(
        color: trackColor ?? context.colors.backgroundElevated,
        borderRadius: trackRadius,
      ),
      child: RepaintBoundary(
        child: FractionallySizedBox(
          widthFactor: fraction,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: AppShapes.decoration(
              gradient: fill,
              borderRadius: fillRadius,
              shadows: glow && fraction > 0
                  ? glowOf(glowColor ?? fill.colors.last, height)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedProgressBar extends StatefulWidget {
  const _AnimatedProgressBar({
    required this.progress,
    required this.delay,
    required this.height,
    this.trackColor,
    this.glowColor,
    this.gradient,
    this.glow = true,
    this.flush = false,
  });

  final double progress;
  final Duration delay;
  final double height;
  final Color? trackColor;
  final Color? glowColor;
  final LinearGradient? gradient;
  final bool glow;
  final bool flush;

  @override
  State<_AnimatedProgressBar> createState() => _AnimatedProgressBarState();
}

class _AnimatedProgressBarState extends State<_AnimatedProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.expandCurve,
  );
  late final Tween<double> _tween = Tween<double>(
    begin: 0,
    end: widget.progress,
  );
  late final Animation<double> _value = _tween.animate(_curve);
  Timer? _startTimer;

  @override
  void initState() {
    super.initState();
    _startTimer = Timer(widget.delay, _controller.forward);
  }

  @override
  void didUpdateWidget(_AnimatedProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.progress == _tween.end) return;
    if (_startTimer?.isActive ?? false) {
      _tween.end = widget.progress;
      return;
    }
    _tween
      ..begin = _value.value
      ..end = widget.progress;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _value,
      builder: (context, child) => AppProgressBar(
        progress: _value.value,
        trackColor: widget.trackColor,
        height: widget.height,
        glowColor: widget.glowColor,
        gradient: widget.gradient,
        glow: widget.glow,
        flush: widget.flush,
      ),
    );
  }
}

class _SmoothProgressBar extends StatefulWidget {
  const _SmoothProgressBar({
    required this.progress,
    required this.height,
    this.trackColor,
    this.glowColor,
    this.gradient,
    this.glow = true,
    this.flush = false,
  });

  final double progress;
  final double height;
  final Color? trackColor;
  final Color? glowColor;
  final LinearGradient? gradient;
  final bool glow;
  final bool flush;

  @override
  State<_SmoothProgressBar> createState() => _SmoothProgressBarState();
}

class _SmoothProgressBarState extends State<_SmoothProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.timerTick,
    value: 1,
  );
  late final Tween<double> _tween = Tween<double>(
    begin: widget.progress,
    end: widget.progress,
  );
  late final Animation<double> _value = _tween.animate(_controller);

  @override
  void didUpdateWidget(_SmoothProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.progress == _tween.end) return;
    if (widget.progress < _value.value) {
      _tween
        ..begin = widget.progress
        ..end = widget.progress;
      _controller.value = 1;
      return;
    }
    _tween
      ..begin = _value.value
      ..end = widget.progress;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _value,
      builder: (context, child) => AppProgressBar(
        progress: _value.value,
        trackColor: widget.trackColor,
        height: widget.height,
        glowColor: widget.glowColor,
        gradient: widget.gradient,
        glow: widget.glow,
        flush: widget.flush,
      ),
    );
  }
}
