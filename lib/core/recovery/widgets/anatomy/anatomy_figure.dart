import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_body_side.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_camera.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_motion.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_painter.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_renderer.dart';

enum AnatomyInteraction { none, spring, free }

class AnatomyFigure extends StatefulWidget {
  const AnatomyFigure({
    super.key,
    required this.mesh,
    required this.palette,
    this.side = MuscleBodySide.front,
    this.turn = 0,
    this.interaction = AnatomyInteraction.spring,
    this.focus,
    this.selected,
    this.label,
    this.labelColor,
    this.onSelect,
    this.onSideChanged,
    this.glow = false,
    this.intro = false,
    this.introTurn = AppMotion.anatomyIntroTurn,
    this.spin = false,
    this.returnsHome = true,
    this.yaw,
    this.floorRing,
  });

  static const double aspectRatio = 0.5;

  final AnatomyMesh mesh;
  final Map<MuscleGroup, Color> palette;
  final MuscleBodySide side;
  final double turn;
  final AnatomyInteraction interaction;
  final MuscleGroup? focus;
  final MuscleGroup? selected;
  final Widget? label;
  final Color? labelColor;
  final ValueChanged<MuscleGroup>? onSelect;
  final ValueChanged<MuscleBodySide>? onSideChanged;
  final bool glow;
  final bool intro;
  final double introTurn;
  final bool spin;
  final bool returnsHome;
  final ValueNotifier<double>? yaw;
  final AnatomyFloorRing? floorRing;

  @override
  State<AnatomyFigure> createState() => _AnatomyFigureState();
}

class _AnatomyFigureState extends State<AnatomyFigure>
    with TickerProviderStateMixin {
  late AnatomyRenderer _renderer = AnatomyRenderer.of(widget.mesh);
  late final AnatomyMotion _motion = AnatomyMotion(yaw: _restYaw)
    ..focus = widget.focus;
  late final Ticker _ticker = createTicker(_tick);
  late MuscleBodySide _facing = widget.side;
  AnimationController? _pulse;
  late final AnimationController _focus = AnimationController(
    vsync: this,
    duration: AppMotion.anatomyFocus,
    value: 1,
  );
  Duration _lastTick = Duration.zero;
  double _pinchStart = 1;
  bool _pinched = false;
  MuscleGroup? _closeUp;
  AnatomyHit? _pin;
  final _CalloutGeometry _callout = _CalloutGeometry();
  bool _calloutRight = true;
  ScrollPosition? _scroll;
  bool _onScreen = true;
  bool _checkQueued = false;
  final AnatomySilhouette _silhouette = AnatomySilhouette();

  double get _restYaw => AnatomyCamera.yawOf(widget.side) + widget.turn;

  @override
  void initState() {
    super.initState();
    _motion.addListener(_reportYaw);
    if (widget.intro) {
      _motion.intro(turn: widget.introTurn, duration: AppMotion.anatomyIntro);
      _wake();
    }
    _syncPulse();
    WidgetsBinding.instance.addPostFrameCallback((_) => _placeCallout());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _followScroll();
    _syncSpin();
  }

  void _reportYaw() => widget.yaw?.value = _motion.yaw;

  void _followScroll() {
    final scroll = widget.spin ? Scrollable.maybeOf(context)?.position : null;
    if (identical(scroll, _scroll)) return;
    _scroll?.removeListener(_queueOnScreenCheck);
    _scroll = scroll?..addListener(_queueOnScreenCheck);
    _queueOnScreenCheck();
  }

  void _queueOnScreenCheck() {
    if (_checkQueued) return;
    _checkQueued = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _checkQueued = false;
        _checkOnScreen();
      })
      ..ensureVisualUpdate();
  }

  void _checkOnScreen() {
    if (!mounted || !widget.spin) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final bounds = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final onScreen =
        bounds.isFinite &&
        !bounds.isEmpty &&
        bounds.overlaps(screen.inflate(AppSizes.s48));
    if (onScreen == _onScreen) return;
    _onScreen = onScreen;
    _syncSpin();
  }

  void _syncSpin() {
    final spinning =
        widget.spin && _onScreen && !MediaQuery.disableAnimationsOf(context);
    _motion.spin = spinning ? AppMotion.anatomySpinSpeed : 0;
    if (spinning) _wake();
  }

  @override
  void didUpdateWidget(AnatomyFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spin != widget.spin) {
      _followScroll();
      _syncSpin();
    }
    if (oldWidget.mesh != widget.mesh) {
      _renderer = AnatomyRenderer.of(widget.mesh);
    }
    _motion.focus = widget.focus;
    if (oldWidget.side != widget.side || oldWidget.turn != widget.turn) {
      _turnToSide();
    }
    _syncPulse();
    if (oldWidget.selected != widget.selected && widget.selected != null) {
      _focus.forward(from: 0);
      _wake();
    }
    if (oldWidget.selected != widget.selected ||
        (oldWidget.label == null) != (widget.label == null)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _placeCallout());
    }
  }

  void _placeCallout() {
    if (!mounted) return;
    final selected = widget.selected;
    final region = selected == null ? null : widget.mesh.regions[selected];
    final size = context.size;
    if (region == null || widget.label == null || size == null) return;
    final anchors = _CalloutLayout.anchorsOf(
      AnatomyProjection(widget.mesh, _motion.camera, size),
      region,
      _pinFor(selected),
    );
    final middle = size.width / 2;
    final left = anchors.map((a) => a.dx).reduce(math.min);
    final right = anchors.map((a) => a.dx).reduce(math.max);
    final onRight = right - middle + _CalloutLayout.sideBias >= middle - left;
    if (onRight == _calloutRight) return;
    setState(() => _calloutRight = onRight);
    _wake();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_queueOnScreenCheck);
    _ticker.dispose();
    _pulse?.dispose();
    _focus.dispose();
    _motion.dispose();
    super.dispose();
  }

  void _turnToSide() {
    final alreadyFacing = AnatomyCamera.sideOf(_motion.yaw) == widget.side;
    _facing = widget.side;
    switch (widget.interaction) {
      case AnatomyInteraction.none:
        _motion.jump(_restYaw);
      case AnatomyInteraction.free when alreadyFacing:
        return;
      case AnatomyInteraction.free:
        if (_closeUp != null) _closeUpOn(null);
        _motion.seek(_restYaw);
        _wake();
      case AnatomyInteraction.spring:
        _motion.seek(_restYaw);
        _wake();
    }
  }

  void _syncPulse() {
    final active = widget.glow && widget.selected != null;
    final pulse = _pulse;
    if (active && pulse == null) {
      _pulse = AnimationController(
        vsync: this,
        duration: AppMotion.anatomyPulse,
      )..repeat(reverse: true);
    } else if (!active && pulse != null) {
      pulse.dispose();
      _pulse = null;
    }
  }

  void _wake() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final seconds =
        (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond;
    _lastTick = elapsed;
    _callout.step = seconds;
    _motion.step(seconds);
    _reportFacing();
    if (!_motion.isSettled) return;
    if (!_callout.resting) {
      _motion.refresh();
      return;
    }
    _ticker.stop();
    _placeCallout();
  }

  void _reportFacing() {
    final onSideChanged = widget.onSideChanged;
    if (onSideChanged == null) return;
    final facing = AnatomyCamera.sideOf(_motion.yaw);
    if (facing == _facing) return;
    _facing = facing;
    onSideChanged(facing);
    _placeCallout();
  }

  void _onScaleStart(ScaleStartDetails details) {
    _motion.hold();
    _pinchStart = _motion.zoom;
    _pinched = details.pointerCount > 1;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount > 1) {
      _pinched = true;
      _motion.scale(_pinchStart * details.scale, details.focalPointDelta);
      return;
    }
    if (_pinched) return;
    _motion.rotate(
      details.focalPointDelta.dx * AppMotion.anatomyTurnPerPixel,
      0,
    );
    _reportFacing();
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _motion.release(
      yawVelocity: _pinched
          ? 0
          : details.velocity.pixelsPerSecond.dx * AppMotion.anatomyTurnPerPixel,
    );
    _wake();
    _placeCallout();
  }

  void _onDragStart(DragStartDetails details) => _motion.hold();

  void _onDragUpdate(DragUpdateDetails details) =>
      _motion.rotate(details.delta.dx * AppMotion.anatomyTurnPerPixel, 0);

  void _onDragEnd(DragEndDetails details) {
    _motion.release(
      yawVelocity:
          details.velocity.pixelsPerSecond.dx * AppMotion.anatomyTurnPerPixel,
      home: widget.spin || !widget.returnsHome ? null : _restYaw,
    );
    _wake();
  }

  AnatomyHit? _pinFor(MuscleGroup? selected) {
    final pin = _pin;
    return pin != null && pin.group == selected ? pin : null;
  }

  void _onTapUp(TapUpDetails details) {
    final size = context.size;
    if (size == null) return;
    final hit = _renderer.pick(details.localPosition, _motion.camera, size);
    if (hit == null) {
      if (_closeUp != null) _closeUpOn(null);
      return;
    }
    setState(() => _pin = hit);
    if (hit.group != _closeUp) _closeUpOn(hit.group);
    _wake();
    widget.onSelect?.call(hit.group);
  }

  void _closeUpOn(MuscleGroup? group) {
    _closeUp = group;
    final body = AnatomyFrame.body(widget.mesh);
    final region = group == null ? null : widget.mesh.regions[group];
    _motion.frameTo(
      region == null ? body : AnatomyFrame.closeUp(widget.mesh, region),
      from: body,
      close: region != null,
      duration: AppMotion.anatomyCloseUp,
      curve: AppMotion.anatomyCloseUpCurve,
    );
    _wake();
    WidgetsBinding.instance.addPostFrameCallback((_) => _placeCallout());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selected = widget.selected;
    final region = selected == null ? null : widget.mesh.regions[selected];
    final label = widget.label;
    final figure = Stack(
      fit: StackFit.expand,
      children: [
        _CloseUpFade(
          motion: _motion,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: AnatomyPainter(
                renderer: _renderer,
                motion: _motion,
                pulse: _pulse,
                focus: widget.glow ? _focus : null,
                silhouette: widget.label == null ? null : _silhouette,
                floorRing: widget.floorRing,
                shading: AnatomyShading(
                  palette: widget.palette,
                  glass: colors.anatomyGlass,
                  rim: colors.anatomyRim,
                  selected: selected,
                  glow: widget.glow,
                ),
              ),
            ),
          ),
        ),
        if (label != null && region != null)
          IgnorePointer(
            child: CustomMultiChildLayout(
              delegate: _CalloutLayout(
                motion: _motion,
                mesh: widget.mesh,
                region: region,
                geometry: _callout,
                onRight: _calloutRight,
                pin: _pinFor(selected),
                silhouette: _silhouette,
              ),
              children: [
                LayoutId(
                  id: _CalloutLayout.connector,
                  child: _CalloutTether(
                    key: ValueKey<Object?>(_pinFor(selected) ?? selected),
                    geometry: _callout,
                    motion: _motion,
                    color: widget.labelColor ?? colors.primary,
                    highlight: colors.anatomyRim,
                  ),
                ),
                LayoutId(
                  id: _CalloutLayout.card,
                  child: _CardSwap(selected: selected, child: label),
                ),
              ],
            ),
          ),
      ],
    );

    return switch (widget.interaction) {
      AnatomyInteraction.none => figure,
      AnatomyInteraction.spring => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: _onDragStart,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        child: figure,
      ),
      AnatomyInteraction.free => ClipRect(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: _onScaleStart,
          onScaleUpdate: _onScaleUpdate,
          onScaleEnd: _onScaleEnd,
          onTapUp: widget.onSelect == null ? null : _onTapUp,
          child: figure,
        ),
      ),
    };
  }
}

class _CardSwap extends StatelessWidget {
  const _CardSwap({required this.selected, required this.child});

  final MuscleGroup? selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.anatomyCardSwap,
      switchInCurve: AppMotion.anatomyCloseUpCurve,
      switchOutCurve: AppMotion.anatomyCloseUpCurve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: AppMotion.anatomyCardSwapScale,
            end: 1,
          ).animate(animation),
          child: child,
        ),
      ),
      child: KeyedSubtree(key: ValueKey<MuscleGroup?>(selected), child: child),
    );
  }
}

class _CloseUpFade extends StatelessWidget {
  const _CloseUpFade({required this.motion, required this.child});

  final AnatomyMotion motion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: motion,
      child: child,
      builder: (context, child) {
        final closeness = motion.closeness;
        if (closeness == 0) return child!;
        return ShaderMask(
          shaderCallback: (bounds) => AppGradientTokens.closeUpFadeMask(
            AppGradientTokens.closeUpSideFadeExtent * closeness,
            horizontal: true,
          ).createShader(bounds),
          child: ShaderMask(
            shaderCallback: (bounds) => AppGradientTokens.closeUpFadeMask(
              AppGradientTokens.closeUpFadeExtent * closeness,
            ).createShader(bounds),
            child: child,
          ),
        );
      },
    );
  }
}

class _CalloutGeometry {
  Offset anchor = Offset.zero;
  Rect card = Rect.zero;
  bool onRight = true;
  Offset? shown;
  double step = 0;
  bool resting = true;
}

class _CalloutLayout extends MultiChildLayoutDelegate {
  _CalloutLayout({
    required this.motion,
    required this.mesh,
    required this.region,
    required this.geometry,
    required this.onRight,
    required this.silhouette,
    required this.pin,
  }) : super(relayout: motion);

  static const String card = 'card';
  static const String connector = 'connector';
  static const double sideBias = AppSpacing.md;
  static const double _edgeInset = AppSpacing.md;
  static const double _lift = AppSpacing.xl4;
  static const double _clearance = AppSpacing.lg;
  static const double _probe = AppSpacing.md;
  static const double _overlapCost = 6;
  static const double _follow = 9;
  static const double _restDistance = 0.5;
  static const double _frame = 1 / 60;

  final AnatomyMotion motion;
  final AnatomyMesh mesh;
  final AnatomyRegion region;
  final _CalloutGeometry geometry;
  final bool onRight;
  final AnatomySilhouette silhouette;
  final AnatomyHit? pin;

  static List<Offset> anchorsOf(
    AnatomyProjection projection,
    AnatomyRegion region,
    AnatomyHit? pin,
  ) {
    if (pin != null && projection.faces(pin.normal)) {
      return [projection.project(pin.point)];
    }
    return projection.anchorsOf(region);
  }

  @override
  void performLayout(Size size) {
    final cardSize = layoutChild(card, BoxConstraints.loose(size));
    layoutChild(connector, BoxConstraints.tight(size));
    positionChild(connector, Offset.zero);

    final anchors = anchorsOf(
      AnatomyProjection(mesh, motion.camera, size),
      region,
      pin,
    );
    var left = anchors.first;
    var right = anchors.first;
    for (final anchor in anchors) {
      if (anchor.dx < left.dx) left = anchor;
      if (anchor.dx > right.dx) right = anchor;
    }
    final anchor = onRight ? right : left;
    final x = onRight ? size.width - cardSize.width - _edgeInset : _edgeInset;
    final maxY = math.max(
      _edgeInset,
      size.height - cardSize.height - _edgeInset,
    );
    final preferred = (anchor.dy - cardSize.height / 2 - _lift).clamp(
      _edgeInset,
      maxY,
    );
    var y = preferred;
    var best = double.infinity;
    for (var top = _edgeInset; top <= maxY; top += _probe) {
      final cost =
          _overlapOf(x, top, cardSize) * _overlapCost + (top - preferred).abs();
      if (cost < best) {
        best = cost;
        y = top;
      }
    }
    final target = Offset(x, y);
    final previous = geometry.shown;
    final step = geometry.step > 0 ? geometry.step : _frame;
    var shown = previous == null
        ? target
        : Offset.lerp(previous, target, 1 - math.exp(-_follow * step))!;
    final resting = (target - shown).distance < _restDistance;
    if (resting) shown = target;
    positionChild(card, shown);
    geometry
      ..anchor = anchor
      ..card = shown & cardSize
      ..onRight = onRight
      ..shown = shown
      ..resting = resting;
  }

  double _overlapOf(double x, double top, Size cardSize) {
    final edge = silhouette.reach(
      top - _clearance,
      top + cardSize.height + _clearance,
      right: onRight,
    );
    if (edge == null) return 0;
    return onRight
        ? math.max(0, edge + _clearance - x)
        : math.max(0, x + cardSize.width + _clearance - edge);
  }

  @override
  bool shouldRelayout(_CalloutLayout oldDelegate) =>
      oldDelegate.motion != motion ||
      oldDelegate.mesh != mesh ||
      oldDelegate.region != region ||
      oldDelegate.geometry != geometry ||
      oldDelegate.onRight != onRight ||
      oldDelegate.silhouette != silhouette ||
      oldDelegate.pin != pin;
}

class _CalloutTether extends StatefulWidget {
  const _CalloutTether({
    super.key,
    required this.geometry,
    required this.motion,
    required this.color,
    required this.highlight,
  });

  final _CalloutGeometry geometry;
  final AnatomyMotion motion;
  final Color color;
  final Color highlight;

  @override
  State<_CalloutTether> createState() => _CalloutTetherState();
}

class _CalloutTetherState extends State<_CalloutTether>
    with TickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: AppMotion.expand,
  )..forward();
  late final AnimationController _flow = AnimationController(
    vsync: this,
    duration: AppMotion.anatomyTether,
  )..repeat();
  late final Animation<double> _grow = CurvedAnimation(
    parent: _reveal,
    curve: AppMotion.expandCurve,
  );

  @override
  void dispose() {
    _reveal.dispose();
    _flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TetherPainter(
        geometry: widget.geometry,
        color: widget.color,
        highlight: widget.highlight,
        grow: _grow,
        flow: _flow,
        repaint: Listenable.merge([widget.motion, _grow, _flow]),
      ),
    );
  }
}

class _TetherPainter extends CustomPainter {
  _TetherPainter({
    required this.geometry,
    required this.color,
    required this.highlight,
    required this.grow,
    required this.flow,
    required Listenable repaint,
  }) : super(repaint: repaint);

  static const double _bend = 0.6;
  static const double _lineWidth = 1.6;
  static const double _glowWidth = AppSizes.s6;
  static const double _glowSigma = AppSizes.s4;
  static const double _core = AppSizes.s4;
  static const double _coreHalo = AppSizes.s10;
  static const double _ripple = AppSizes.s28;
  static const int _ripples = 2;
  static const double _comet = 0.28;
  static const double _cometWidth = 2.6;
  static const double _socket = AppSizes.s3;
  static const double _tail = 0.35;

  final _CalloutGeometry geometry;
  final Color color;
  final Color highlight;
  final Animation<double> grow;
  final Animation<double> flow;

  @override
  void paint(Canvas canvas, Size size) {
    final card = geometry.card;
    final progress = grow.value;
    if (card.isEmpty || progress <= 0) return;
    final anchor = geometry.anchor;
    _paintRipples(canvas, anchor, progress);

    final end = Offset(
      geometry.onRight ? card.left : card.right,
      card.center.dy,
    );
    if (card.contains(anchor) || (end - anchor).distance < _ripple) {
      _paintCore(canvas, anchor, progress);
      return;
    }
    final reach = end.dx - anchor.dx;
    final path = Path()
      ..moveTo(anchor.dx, anchor.dy)
      ..cubicTo(
        anchor.dx + reach * _bend,
        anchor.dy,
        end.dx - reach * _bend,
        end.dy,
        end.dx,
        end.dy,
      );
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * progress);
    final shader = LinearGradient(
      colors: [
        color,
        color.withValues(alpha: _tail),
      ],
    ).createShader(Rect.fromPoints(anchor, end));

    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _glowWidth
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: AppOpacity.buttonGlowStrong)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _glowSigma),
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _lineWidth
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );

    if (progress >= 1) {
      final head = flow.value * (1 + _comet);
      final from = (head - _comet).clamp(0.0, 1.0) * metric.length;
      final to = head.clamp(0.0, 1.0) * metric.length;
      if (to > from) {
        final streak = metric.extractPath(from, to);
        final tip = metric.getTangentForOffset(to)!.position;
        final tail = metric.getTangentForOffset(from)!.position;
        canvas.drawPath(
          streak,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = _cometWidth
            ..strokeCap = StrokeCap.round
            ..shader = LinearGradient(
              colors: [highlight.withValues(alpha: 0), highlight],
            ).createShader(Rect.fromPoints(tail, tip)),
        );
      }
      canvas.drawCircle(end, _socket, Paint()..color = color);
      canvas.drawCircle(
        end,
        _socket * 2,
        Paint()
          ..color = color.withValues(alpha: AppOpacity.buttonGlow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _socket),
      );
    }
    _paintCore(canvas, anchor, progress);
  }

  void _paintRipples(Canvas canvas, Offset anchor, double progress) {
    for (var i = 0; i < _ripples; i++) {
      final phase = (flow.value + i / _ripples) % 1;
      final fade = (1 - phase) * progress;
      canvas.drawCircle(
        anchor,
        _core + (_ripple - _core) * Curves.easeOut.transform(phase),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _lineWidth
          ..color = color.withValues(alpha: AppOpacity.guideGlow * fade),
      );
    }
  }

  void _paintCore(Canvas canvas, Offset anchor, double progress) {
    canvas.drawCircle(
      anchor,
      _coreHalo * progress,
      Paint()
        ..color = color.withValues(alpha: AppOpacity.buttonGlowStrong)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _core),
    );
    canvas.drawCircle(anchor, _core * progress, Paint()..color = highlight);
    canvas.drawCircle(
      anchor,
      _core * progress,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _lineWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_TetherPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.highlight != highlight ||
      oldDelegate.geometry != geometry;
}
