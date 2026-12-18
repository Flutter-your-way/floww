import 'dart:async';

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/widgets/layout/measure_size.dart';

class WorkoutContentHeightHold extends StatefulWidget {
  const WorkoutContentHeightHold({
    super.key,
    required this.trigger,
    required this.child,
  });

  final Object? trigger;
  final Widget child;

  @override
  State<WorkoutContentHeightHold> createState() =>
      _WorkoutContentHeightHoldState();
}

class _WorkoutContentHeightHoldState extends State<WorkoutContentHeightHold> {
  double _lastHeight = 0;
  double _minHeight = 0;
  Timer? _release;

  @override
  void didUpdateWidget(WorkoutContentHeightHold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger == oldWidget.trigger) return;
    _minHeight = _lastHeight;
    _release?.cancel();
    _release = Timer(AppMotion.contentHeightHold, _releaseHold);
  }

  @override
  void dispose() {
    _release?.cancel();
    super.dispose();
  }

  void _releaseHold() {
    if (!mounted) return;
    setState(() => _minHeight = 0);
  }

  void _onSize(Size size) => _lastHeight = size.height;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.expand,
      curve: AppMotion.expandCurve,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: _minHeight),
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: MeasureSize(onChange: _onSize, child: widget.child),
        ),
      ),
    );
  }
}
