import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';

class AppCollapsibleSection extends StatefulWidget {
  const AppCollapsibleSection({
    super.key,
    required this.visible,
    required this.child,
    this.gap = 0,
    this.animateIn = false,
    this.duration = AppMotion.expand,
    this.expandCurve = AppMotion.expandCurve,
    this.fadeInCurve = AppMotion.fadeIn,
    this.collapseCurve = AppMotion.collapseCurve,
    this.fadeOutCurve = AppMotion.fadeIn,
  });

  final bool visible;
  final Widget child;
  final double gap;
  final bool animateIn;
  final Duration duration;
  final Curve expandCurve;
  final Curve fadeInCurve;
  final Curve collapseCurve;
  final Curve fadeOutCurve;

  @override
  State<AppCollapsibleSection> createState() => _AppCollapsibleSectionState();
}

class _AppCollapsibleSectionState extends State<AppCollapsibleSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: widget.visible && !widget.animateIn ? 1 : 0,
  );

  late final Animation<double> _size = CurvedAnimation(
    parent: _controller,
    curve: widget.expandCurve,
    reverseCurve: widget.collapseCurve,
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: widget.fadeInCurve,
    reverseCurve: widget.fadeOutCurve,
  );

  @override
  void initState() {
    super.initState();
    if (widget.visible && widget.animateIn) _controller.forward();
  }

  @override
  void didUpdateWidget(AppCollapsibleSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible == oldWidget.visible) return;
    if (widget.visible) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_controller.isDismissed) return const SizedBox.shrink();
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _size.value,
            child: child,
          ),
        );
      },
      child: FadeTransition(
        opacity: _fade,
        child: RepaintBoundary(
          child: _AppCollapsibleContent(gap: widget.gap, child: widget.child),
        ),
      ),
    );
  }
}

class _AppCollapsibleContent extends StatelessWidget {
  const _AppCollapsibleContent({required this.gap, required this.child});

  final double gap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: gap),
        child,
      ],
    );
  }
}
