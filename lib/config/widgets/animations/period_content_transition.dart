import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/widgets/animations/app_pop_reveal.dart';

class PeriodContentTransition extends StatelessWidget {
  const PeriodContentTransition({
    super.key,
    required this.contentKey,
    required this.movedBack,
    required this.child,
    this.slide = true,
  });

  static const Interval _fadeIn = Interval(0.35, 1, curve: Curves.easeOut);

  final Key contentKey;
  final bool movedBack;
  final Widget child;
  final bool slide;

  @override
  Widget build(BuildContext context) {
    final enterFrom = movedBack ? -1.0 : 1.0;
    final duration = slide ? AppMotion.expand : AppMotion.expandSoft;
    final fade = slide ? _fadeIn : AppMotion.expandGentleFade;

    return AnimatedSize(
      duration: duration,
      curve: slide ? AppMotion.expandCurve : AppMotion.expandGentleCurve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: slide ? AppMotion.expandCurve : Curves.linear,
        switchOutCurve: slide ? AppMotion.collapseCurve : Curves.linear,
        layoutBuilder: (current, previous) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            for (final child in previous)
              Positioned(top: 0, left: 0, right: 0, child: child),
            ?current,
          ],
        ),
        transitionBuilder: (child, animation) {
          final opacity = CurvedAnimation(parent: animation, curve: fade);
          if (!slide) return FadeTransition(opacity: opacity, child: child);
          final isIncoming = child.key == contentKey;
          final dx = isIncoming ? enterFrom : -enterFrom;
          return FadeTransition(
            opacity: opacity,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(dx * AppMotion.periodContentSlide, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: contentKey,
          child: AppPopRevealScope(child: child),
        ),
      ),
    );
  }
}
