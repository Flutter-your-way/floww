import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';

class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.haptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool haptic;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  static int? _claimedPointer;

  bool _isPressed = false;
  int? _pointer;
  Offset _origin = Offset.zero;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_claimedPointer == event.pointer) return;
    _claimedPointer = event.pointer;
    _pointer = event.pointer;
    _origin = event.position;
    _setPressed(true);
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    if ((event.position - _origin).distance > kTouchSlop) _release();
  }

  void _handlePointerEnd(PointerEvent event) {
    if (_claimedPointer == event.pointer) _claimedPointer = null;
    if (event.pointer == _pointer) _release();
  }

  void _release() {
    _pointer = null;
    _setPressed(false);
  }

  void _handleTap() {
    if (widget.haptic) HapticManager.selection();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Listener(
      onPointerDown: enabled ? _handlePointerDown : null,
      onPointerMove: enabled ? _handlePointerMove : null,
      onPointerUp: enabled ? _handlePointerEnd : null,
      onPointerCancel: enabled ? _handlePointerEnd : null,
      child: GestureDetector(
        onTap: enabled ? _handleTap : null,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _isPressed ? AppMotion.pressScale : 1,
          duration: AppMotion.pressGentle,
          curve: AppMotion.expandGentleCurve,
          child: widget.child,
        ),
      ),
    );
  }
}
