import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/core/achievements/widgets/achievement_unlock_exit.dart';

class AchievementUnlockRoute extends PopupRoute<void> {
  AchievementUnlockRoute({
    required this.builder,
    required this.onDisposed,
    required this.fadesIn,
    required this._isCovered,
  });

  final Widget Function(BuildContext context, VoidCallback onCovered) builder;
  final VoidCallback onDisposed;
  final bool fadesIn;
  bool _isCovered;

  @override
  bool get opaque => _isCovered;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration =>
      fadesIn ? AppMotion.unlockClose : Duration.zero;

  @override
  Duration get reverseTransitionDuration => AppMotion.unlockClose;

  void _cover() {
    if (_isCovered) return;
    _isCovered = true;
    if ((animation?.isCompleted ?? false) && overlayEntries.isNotEmpty) {
      overlayEntries.first.opaque = true;
    }
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: Material(
      type: MaterialType.transparency,
      child: builder(context, _cover),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => AchievementUnlockExit(
    animation: animation,
    isStill: fadesIn,
    child: child,
  );

  @override
  void dispose() {
    onDisposed();
    super.dispose();
  }
}
