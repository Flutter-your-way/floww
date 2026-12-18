import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:flutter/material.dart';

class OnboardingScrollFade extends StatefulWidget {
  const OnboardingScrollFade({
    super.key,
    required this.child,
    this.padding,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  static const double topLength = AppSizes.s56;
  static const double bottomLength = AppSizes.s80;

  @override
  State<OnboardingScrollFade> createState() => _OnboardingScrollFadeState();
}

class _OnboardingScrollFadeState extends State<OnboardingScrollFade> {
  double _top = 0;
  double _bottom = 0;

  bool _onMetrics(ScrollMetrics metrics) {
    final top = (metrics.extentBefore / OnboardingScrollFade.topLength)
        .clamp(0.0, 1.0);
    final bottom = (metrics.extentAfter / OnboardingScrollFade.bottomLength)
        .clamp(0.0, 1.0);
    if (top != _top || bottom != _bottom) {
      setState(() {
        _top = top;
        _bottom = bottom;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final scroll = NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) => _onMetrics(n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => _onMetrics(n.metrics),
        child: SingleChildScrollView(
          padding: widget.padding,
          child: widget.child,
        ),
      ),
    );
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        final height = bounds.height <= 0 ? 1.0 : bounds.height;
        final topLength = (OnboardingScrollFade.topLength / height).clamp(
          0.0,
          0.5,
        );
        final bottomLength = (OnboardingScrollFade.bottomLength / height)
            .clamp(0.0, 0.5);
        return AppGradientTokens.softScrollFade(
          topLength: topLength,
          bottomLength: bottomLength,
          topStrength: _top,
          bottomStrength: _bottom,
        ).createShader(bounds);
      },
      child: scroll,
    );
  }
}
