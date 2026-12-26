import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';

class AchievementUnlockExit extends StatefulWidget {
  const AchievementUnlockExit({
    super.key,
    required this.animation,
    required this.isStill,
    required this.child,
  });

  final Animation<double> animation;
  final bool isStill;
  final Widget child;

  @override
  State<AchievementUnlockExit> createState() => _AchievementUnlockExitState();
}

class _AchievementUnlockExitState extends State<AchievementUnlockExit> {
  final SnapshotController _snapshot = SnapshotController();
  late final Animation<double> _opacity = CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeInOut,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: widget.isStill ? 1 : AppMotion.unlockCloseScale,
    end: 1,
  ).animate(_opacity);

  @override
  void initState() {
    super.initState();
    widget.animation.addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) =>
      _snapshot.allowSnapshotting = status == AnimationStatus.reverse;

  @override
  void dispose() {
    widget.animation.removeStatusListener(_onStatus);
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _scale,
        child: SnapshotWidget(
          controller: _snapshot,
          mode: SnapshotMode.permissive,
          child: widget.child,
        ),
      ),
    );
  }
}
