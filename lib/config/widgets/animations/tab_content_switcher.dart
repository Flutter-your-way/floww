import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';

class TabContentSwitcher extends StatelessWidget {
  const TabContentSwitcher({
    super.key,
    required this.reverse,
    required this.child,
    this.duration = AppMotion.tabSwitch,
  });

  final bool reverse;
  final Widget child;
  final Duration duration;

  static Widget _layoutBuilder(List<Widget> entries) {
    if (entries.isEmpty) return const SizedBox.shrink();

    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: entries,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.tabSwitchSizeCurve,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      child: PageTransitionSwitcher(
        duration: duration,
        reverse: reverse,
        layoutBuilder: _layoutBuilder,
        transitionBuilder: (child, primaryAnimation, secondaryAnimation) =>
            _TabContentTransition(
              animation: primaryAnimation,
              secondaryAnimation: secondaryAnimation,
              child: child,
            ),
        child: child,
      ),
    );
  }
}

class _TabContentTransition extends StatelessWidget {
  const _TabContentTransition({
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      builder: (context, child) {
        final enter = AppMotion.tabSwitchCurve.transform(animation.value);
        final exit = AppMotion.tabSwitchExitCurve.transform(
          secondaryAnimation.value,
        );
        final fadeIn = AppMotion.tabSwitchFadeIn.transform(animation.value);
        final fadeOut = AppMotion.tabSwitchFadeOut.transform(
          secondaryAnimation.value,
        );

        final isLeaving =
            animation.status == AnimationStatus.reverse ||
            secondaryAnimation.status == AnimationStatus.forward ||
            secondaryAnimation.status == AnimationStatus.completed;

        return IgnorePointer(
          ignoring: isLeaving,
          child: Opacity(
            opacity: (fadeIn * (1 - fadeOut)).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(
                AppMotion.slideDistanceTab * ((1 - enter) - exit),
                0,
              ),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
