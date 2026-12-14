import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';

class FlowPeriodSwipeArea extends StatefulWidget {
  const FlowPeriodSwipeArea({
    super.key,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.child,
    this.peek = false,
  });

  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final Widget child;
  final bool peek;

  @override
  State<FlowPeriodSwipeArea> createState() => _FlowPeriodSwipeAreaState();
}

class _FlowPeriodSwipeAreaState extends State<FlowPeriodSwipeArea>
    with SingleTickerProviderStateMixin {
  static const Duration _peekDelay = Duration(milliseconds: 700);
  static const Duration _peekDuration = Duration(milliseconds: 1400);
  static const double _peekDistance = AppSizes.s24;

  late final AnimationController _peek = AnimationController(
    vsync: this,
    duration: _peekDuration,
  );
  late final Animation<double> _peekOffset = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0,
        end: _peekDistance,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: _peekDistance,
        end: 0,
      ).chain(CurveTween(curve: AppGlass.indicatorPopCurve)),
      weight: 45,
    ),
    TweenSequenceItem(tween: ConstantTween<double>(0), weight: 25),
  ]).animate(_peek);
  bool _hasPeeked = false;

  @override
  void initState() {
    super.initState();
    _schedulePeek();
  }

  @override
  void didUpdateWidget(FlowPeriodSwipeArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedulePeek();
  }

  void _schedulePeek() {
    if (!widget.peek || _hasPeeked) return;
    _hasPeeked = true;
    Future<void>.delayed(_peekDelay, () async {
      if (!mounted || _isDragging) return;
      await _peek.forward(from: 0);
      if (!mounted || !widget.peek || _isDragging) return;
      await _peek.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _peek.dispose();
    super.dispose();
  }

  static const double _distanceThreshold = AppSizes.s56;
  static const double _flingVelocity = 320;
  static const double _followFactor = 0.35;
  static const double _blockedFactor = 0.12;
  static const double _maxFollow = AppSizes.s48;

  double _dragDx = 0;
  bool _isDragging = false;

  bool _canMove(double dx) => dx > 0 ? widget.canGoPrevious : widget.canGoNext;

  void _onUpdate(DragUpdateDetails details) {
    if (_peek.isAnimating) _peek.stop();
    setState(() {
      _isDragging = true;
      _dragDx += details.delta.dx;
    });
  }

  void _onEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final dx = _dragDx;
    setState(() {
      _isDragging = false;
      _dragDx = 0;
    });
    final isSwipe =
        dx.abs() >= _distanceThreshold || velocity.abs() >= _flingVelocity;
    if (!isSwipe) return;
    final direction = dx != 0 ? dx : velocity;
    if (!_canMove(direction)) {
      HapticManager.light();
      return;
    }
    HapticManager.selection();
    if (direction > 0) {
      widget.onPrevious();
    } else {
      widget.onNext();
    }
  }

  void _onCancel() {
    setState(() {
      _isDragging = false;
      _dragDx = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final factor = _canMove(_dragDx) ? _followFactor : _blockedFactor;
    final follow = (_dragDx * factor).clamp(-_maxFollow, _maxFollow);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: _onUpdate,
      onHorizontalDragEnd: _onEnd,
      onHorizontalDragCancel: _onCancel,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: follow),
        duration: _isDragging ? Duration.zero : AppGlass.indicatorTravel,
        curve: AppGlass.indicatorPopCurve,
        child: widget.child,
        builder: (context, offset, child) => AnimatedBuilder(
          animation: _peekOffset,
          child: child,
          builder: (context, child) => Transform.translate(
            offset: Offset(offset + _peekOffset.value, 0),
            child: child,
          ),
        ),
      ),
    );
  }
}
