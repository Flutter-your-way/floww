import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';

class PeriodContentTransition extends StatelessWidget {
  const PeriodContentTransition({
    super.key,
    required this.contentKey,
    required this.movedBack,
    required this.child,
  });

  static const Interval _fadeIn = Interval(0.35, 1, curve: Curves.easeOut);

  final Key contentKey;
  final bool movedBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final enterFrom = movedBack ? -1.0 : 1.0;

    return AnimatedSize(
      duration: AppMotion.expand,
      curve: AppMotion.expandCurve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.expand,
        switchInCurve: AppMotion.expandCurve,
        switchOutCurve: AppMotion.collapseCurve,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == contentKey;
          final dx = isIncoming ? enterFrom : -enterFrom;
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: _fadeIn),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(dx * AppMotion.periodContentSlide, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(key: contentKey, child: child),
      ),
    );
  }
}
