import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/layout/measure_size.dart';

typedef WorkoutPinnedBodyBuilder =
    Widget Function(
      BuildContext context,
      double topInset,
      ValueListenable<double> contentFadeEnd,
    );

class WorkoutPinnedHeader extends StatefulWidget {
  const WorkoutPinnedHeader({
    super.key,
    required this.title,
    required this.tabs,
    required this.bodyBuilder,
  });

  static const double contentFadeLength = AppSpacing.xl;

  final Widget title;
  final Widget tabs;
  final WorkoutPinnedBodyBuilder bodyBuilder;

  @override
  State<WorkoutPinnedHeader> createState() => _WorkoutPinnedHeaderState();
}

class _WorkoutPinnedHeaderState extends State<WorkoutPinnedHeader>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _shift = ValueNotifier(0);
  final ValueNotifier<double> _fadeEnd = ValueNotifier(0);
  late final AnimationController _snap = AnimationController(
    vsync: this,
    duration: AppMotion.expand,
  );
  Animation<double>? _snapTween;

  double _titleExtent = AppSpacing.lg + AppSizes.s44 + AppSpacing.md;
  double _tabsExtent = AppSizes.s44;
  double _statusTop = 0;
  double _pixels = 0;

  @override
  void initState() {
    super.initState();
    _shift.addListener(_syncBottom);
    _snap.addListener(_onSnapTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _statusTop = MediaQuery.paddingOf(context).top;
    _syncBottom();
  }

  @override
  void dispose() {
    _snap.dispose();
    _shift.dispose();
    _fadeEnd.dispose();
    super.dispose();
  }

  void _syncBottom() {
    _fadeEnd.value =
        _statusTop +
        _titleExtent -
        _shift.value +
        _tabsExtent +
        WorkoutPinnedHeader.contentFadeLength;
  }

  void _setShift(double value) {
    _shift.value = value.clamp(0.0, math.min(_titleExtent, _pixels));
  }

  void _onSnapTick() {
    final tween = _snapTween;
    if (tween != null) _setShift(tween.value);
  }

  void _settle() {
    final shift = _shift.value;
    if (shift <= 0 || shift >= _titleExtent) return;
    final canHide = _pixels >= _titleExtent;
    final target = canHide && shift > _titleExtent / 2 ? _titleExtent : 0.0;
    _snapTween = Tween(
      begin: shift,
      end: target,
    ).animate(CurvedAnimation(parent: _snap, curve: AppMotion.expandCurve));
    _snap.forward(from: 0);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final metrics = notification.metrics;
    _pixels = math.max(0.0, metrics.pixels);
    switch (notification) {
      case ScrollStartNotification():
        _snap.stop();
      case ScrollUpdateNotification(:final scrollDelta?)
          when !metrics.outOfRange:
        _snap.stop();
        _setShift(_shift.value + scrollDelta);
      case ScrollEndNotification():
        _setShift(_shift.value);
        _settle();
      default:
        _setShift(_shift.value);
    }
    return false;
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    _pixels = math.max(0.0, notification.metrics.pixels);
    _setShift(_shift.value);
    return false;
  }

  void _onTitleSize(Size size) {
    if (!mounted || size.height == _titleExtent) return;
    setState(() => _titleExtent = size.height);
    _setShift(_shift.value);
    _syncBottom();
  }

  void _onTabsSize(Size size) {
    if (!mounted || size.height == _tabsExtent) return;
    setState(() => _tabsExtent = size.height);
    _syncBottom();
  }

  @override
  Widget build(BuildContext context) {
    final title = MeasureSize(
      onChange: _onTitleSize,
      child: Padding(
        padding: EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.md),
        child: widget.title,
      ),
    );
    final tabs = MeasureSize(onChange: _onTabsSize, child: widget.tabs);

    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _onMetrics,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.bodyBuilder(
              context,
              _statusTop + _titleExtent + _tabsExtent,
              _fadeEnd,
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder<double>(
            valueListenable: _shift,
            builder: (context, shift, child) {
              final progress = _titleExtent <= 0
                  ? 0.0
                  : (shift / _titleExtent).clamp(0.0, 1.0);
              return Transform.translate(
                offset: Offset(0, -shift),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: _statusTop),
                    IgnorePointer(
                      ignoring: progress >= 1,
                      child: Opacity(opacity: 1 - progress, child: title),
                    ),
                    tabs,
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
