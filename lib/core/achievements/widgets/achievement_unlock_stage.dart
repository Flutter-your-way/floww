import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/frames/frame_settle.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/effects/confetti_burst.dart';
import 'package:floww/config/widgets/progress/page_dots.dart';
import 'package:floww/core/achievements/models/achievement_unlock_frame.dart';
import 'package:floww/core/achievements/models/achievement_unlock_layout.dart';
import 'package:floww/core/achievements/view_models/achievement_unlock_view_model.dart';
import 'package:floww/core/achievements/widgets/achievement_medal_art.dart';
import 'package:floww/core/achievements/widgets/achievement_unlock_canvas.dart';
import 'package:floww/core/achievements/widgets/achievement_unlock_copy.dart';

typedef _HapticCue = (double, Future<void> Function());

class AchievementUnlockStage extends StatefulWidget {
  const AchievementUnlockStage({
    super.key,
    required this.viewModel,
    required this.art,
    required this.onCovered,
    required this.onRevealed,
    required this.onFinished,
    this.page,
  });

  final AchievementUnlockViewModel viewModel;
  final AchievementMedalArt art;
  final ui.Image? page;
  final VoidCallback onCovered;
  final VoidCallback onRevealed;
  final VoidCallback onFinished;

  @override
  State<AchievementUnlockStage> createState() => _AchievementUnlockStageState();
}

class _AchievementUnlockStageState extends State<AchievementUnlockStage>
    with TickerProviderStateMixin {
  static const double _swayYaw = 0.3;
  static const double _swayPitch = 0.1;
  static const double _floatRatio = 0.025;
  static const double _startScale = 0.7;
  static const double _exitScale = 0.1;
  static const double _breath = 0.08;
  static const double _dragTurn = 0.012;
  static const double _flingTurn = 0.0022;
  static const double _tapSpeed = 14;
  static const double _bounce = 0.09;
  static const double _flash = 0.9;
  static const double _sweepStart = 1.1;
  static const double _sweepPeriod = 4.2;
  static const double _sweepLength = 1.1;
  static const double _tau = math.pi * 2;
  static const SpringDescription _spinSpring = SpringDescription(
    mass: 1,
    stiffness: 26,
    damping: 7,
  );

  static final List<_HapticCue> _cues = [
    (AppMotion.unlockLand, HapticManager.heavy),
    (0.43, HapticManager.success),
    (0.6, HapticManager.selection),
    (0.66, HapticManager.selection),
    (0.72, HapticManager.selection),
    (0.78, HapticManager.selection),
    (AppMotion.unlockXpLand, HapticManager.heavy),
  ];

  late final AnimationController _intro =
      AnimationController(vsync: this, duration: AppMotion.unlockIntro)
        ..addListener(_onIntro)
        ..addStatusListener(_onIntroStatus);
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: AppMotion.unlockBurst,
  );
  late final Animation<double> _confetti = _burst.drive(
    Animatable.fromCallback(
      (value) => value <= 0
          ? 0
          : AppMotion.unlockConfettiStart +
                value * (1 - AppMotion.unlockConfettiStart),
    ),
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: AppMotion.unlockExit,
  );
  late final AnimationController _spin = AnimationController.unbounded(
    vsync: this,
  );
  late final Ticker _ticker = createTicker(_onTick);
  final ValueNotifier<double> _time = ValueNotifier(0);
  late final Listenable _frame = Listenable.merge([
    _time,
    _intro,
    _burst,
    _exit,
    _spin,
  ]);

  int _nextCue = 0;
  bool _hasStarted = false;
  bool _reducedMotion = false;
  bool _hasLanded = false;
  bool _isLeaving = false;
  late final bool _isFirst = widget.viewModel.isFirst;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _hasLanded = true;
      _nextCue = _cues.length;
      _intro.value = 1;
      HapticManager.success();
      return;
    }
    unawaited(_play());
  }

  Future<void> _play() async {
    await FrameSettle.wait(AppMotion.unlockSettle);
    if (!mounted) return;
    _ticker.start();
    unawaited(_intro.forward(from: _isFirst ? 0 : AppMotion.unlockQueuedStart));
  }

  void _onTick(Duration elapsed) =>
      _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;

  void _onIntro() {
    final value = _intro.value;
    _HapticCue? due;
    while (_nextCue < _cues.length && value >= _cues[_nextCue].$1) {
      due = _cues[_nextCue++];
    }
    if (due != null) unawaited(due.$2());
    if (_hasLanded || value < AppMotion.unlockLand) return;
    _hasLanded = true;
    _burst.forward(from: 0);
    widget.onCovered();
  }

  void _onIntroStatus(AnimationStatus status) {
    if (status.isCompleted) widget.onRevealed();
  }

  bool get _canContinue =>
      !_isLeaving && _intro.value >= AppMotion.unlockActionIn.begin;

  void _skipIntro() {
    if (_isLeaving || !_intro.isAnimating) return;
    if (_intro.value < AppMotion.unlockLand) return;
    _intro.animateTo(
      1,
      duration: AppMotion.unlockSkip,
      curve: AppMotion.unlockSkipCurve,
    );
  }

  void _onMedalTap() {
    if (_reducedMotion) return;
    if (!_canContinue) {
      _skipIntro();
      return;
    }
    HapticManager.heavy();
    _burst.forward(from: 0);
    _spinTo(_restNear(_spin.value) + _tau, _tapSpeed);
  }

  void _onMedalDrag(DragUpdateDetails details) {
    if (!_canContinue) return;
    _spin.value -= details.delta.dx * _dragTurn;
  }

  void _onMedalRelease(DragEndDetails details) {
    if (!_canContinue) return;
    final speed = -details.velocity.pixelsPerSecond.dx * _dragTurn;
    final reach =
        _spin.value - details.velocity.pixelsPerSecond.dx * _flingTurn;
    HapticManager.light();
    _spinTo(_restNear(reach), speed);
  }

  double _restNear(double angle) => (angle / _tau).roundToDouble() * _tau;

  void _spinTo(double target, double speed) {
    _spin.animateWith(
      SpringSimulation(_spinSpring, _spin.value, target, speed),
    );
  }

  Future<void> _continue() async {
    if (_isLeaving) return;
    _isLeaving = true;
    HapticManager.medium();
    if (!_reducedMotion && !widget.viewModel.isLast) {
      await _exit.forward().orCancel.catchError((Object _) {});
    }
    if (mounted) widget.onFinished();
  }

  AchievementUnlockFrame _frameOf(double medal) {
    final value = _intro.value;
    final time = _time.value;
    final turn = AppMotion.unlockTurn.transform(value);
    final grow = AppMotion.unlockGrow.transform(value);
    final leaving = AppMotion.unlockExitCurve.transform(_exit.value);
    final bounce = math.sin(
      AppMotion.unlockBounce.transform(_burst.value) * math.pi,
    );
    final flash = math.sin(
      AppMotion.unlockFlash.transform(_burst.value) * math.pi,
    );
    final sinceSweep = time - _sweepStart;
    final sweep = (sinceSweep % _sweepPeriod) / _sweepLength;

    return AchievementUnlockFrame(
      dim: _isFirst ? AppMotion.unlockDim.transform(value) : 1,
      light: AppMotion.unlockLight.transform(value) * (1 - leaving),
      glow:
          AppMotion.unlockGlow.transform(value) *
          (1 + math.sin(time * 1.4) * _breath + flash * _flash) *
          (1 - leaving),
      ring: AppMotion.unlockRing.transform(_burst.value),
      yaw:
          _spin.value -
          (1 - turn) * _tau +
          math.sin(time * 0.9) * _swayYaw * turn,
      pitch: math.sin(time * 0.7) * _swayPitch * turn,
      scale:
          (_startScale + (1 - _startScale) * grow) *
          (1 + bounce * _bounce) *
          (1 - leaving * _exitScale),
      lift:
          (1 - grow) * medal / 4 +
          math.sin(time * 1.4) * medal * _floatRatio * turn,
      sweep: sinceSweep < 0 || sweep >= 1 ? null : -1 + sweep * 2,
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _intro.dispose();
    _burst.dispose();
    _exit.dispose();
    _spin.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final colors = context.colors;
    final metal = widget.art.metal;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final layout = AchievementUnlockLayout.of(size);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _skipIntro,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AchievementUnlockCanvas(
                repaint: _frame,
                frameOf: () => _frameOf(layout.medal),
                art: widget.art,
                base: colors.backgroundPrimary,
                shine: colors.textPrimary,
                page: _isFirst ? widget.page : null,
                confetti: ConfettiPainter(
                  progress: _confetti,
                  origin: const Alignment(
                    0,
                    AchievementUnlockLayout.centerY * 2 - 1,
                  ),
                  palette: [
                    metal.first,
                    colors.primary,
                    colors.textPrimary,
                    colors.accentOrange,
                    colors.accentViolet,
                    colors.hydrationAccent,
                  ],
                  count: ConfettiPainter.maxCount,
                ),
              ),
              Positioned.fromRect(
                rect: layout.medalRect,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _onMedalTap,
                  onHorizontalDragUpdate: _onMedalDrag,
                  onHorizontalDragEnd: _onMedalRelease,
                ),
              ),
              Positioned(
                top: layout.medalRect.bottom + AppSpacing.xl5,
                left: AppSpacing.xl3,
                right: AppSpacing.xl3,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _exit,
                      builder: (context, child) =>
                          Opacity(opacity: 1 - _exit.value, child: child),
                      child: _UnlockDetails(
                        viewModel: viewModel,
                        progress: _intro,
                        metal: metal,
                        width: size.width - AppSpacing.xl3 * 2,
                        onContinue: _continue,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UnlockDetails extends StatelessWidget {
  const _UnlockDetails({
    required this.viewModel,
    required this.progress,
    required this.metal,
    required this.width,
    required this.onContinue,
  });

  final AchievementUnlockViewModel viewModel;
  final Animation<double> progress;
  final List<Color> metal;
  final double width;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            label: viewModel.announcement,
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: width,
                child: AchievementUnlockCopy(
                  progress: progress,
                  headline: viewModel.headline,
                  badge: viewModel.current.title,
                  message: viewModel.praise,
                  xpAmount: viewModel.xpAmount,
                  xpUnit: viewModel.xpUnit,
                  metal: metal,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xl),
        UnlockRise(
          progress: progress,
          interval: AppMotion.unlockActionIn,
          child: Column(
            children: [
              if (viewModel.hasQueue) ...[
                PageDots(count: viewModel.count, activeIndex: viewModel.index),
                SizedBox(height: AppSpacing.xl2),
              ],
              _UnlockAction(
                progress: progress,
                label: viewModel.actionLabel,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _UnlockAction extends StatelessWidget {
  const _UnlockAction({
    required this.progress,
    required this.label,
    required this.onPressed,
  });

  final Animation<double> progress;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) => IgnorePointer(
        ignoring: progress.value <= AppMotion.unlockActionIn.begin,
        child: child,
      ),
      child: PillButton(
        variant: PillButtonVariant.primary,
        width: double.infinity,
        label: label,
        onPressed: onPressed,
      ),
    );
  }
}
