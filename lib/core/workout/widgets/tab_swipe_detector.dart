import 'package:flutter/material.dart';

import 'package:floww/config/utils/haptics/haptic_manager.dart';

class TabSwipeDetector extends StatelessWidget {
  const TabSwipeDetector({
    super.key,
    required this.onStep,
    required this.child,
  });

  static const double _flickVelocity = 600;

  final ValueChanged<int> onStep;
  final Widget child;

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dx;
    if (velocity.abs() < _flickVelocity) return;
    HapticManager.selection();
    onStep(velocity < 0 ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: _onDragEnd,
      child: child,
    );
  }
}
