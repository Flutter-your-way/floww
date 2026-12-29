import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/home/models/home_body_view_data.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_figure.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_glow.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_layout.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_pin_row.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_score.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/models/muscle_recovery_status.dart';

class HomeBodyHero extends StatefulWidget {
  const HomeBodyHero({
    super.key,
    required this.percent,
    required this.isEmpty,
    required this.mode,
    required this.pins,
    required this.mesh,
    required this.statuses,
    this.needsCheckIn = false,
    this.caption,
    this.onCaptionTap,
    this.onCheckIn,
    this.onScoreTap,
    this.onModeTap,
    this.onBodyTap,
    this.onPinTap,
  });

  final int percent;
  final bool isEmpty;
  final AppThemeMode mode;
  final List<HomeBodyPinData> pins;
  final AnatomyMesh? mesh;
  final Map<MuscleGroup, MuscleRecoveryStatus> statuses;
  final bool needsCheckIn;
  final String? caption;
  final VoidCallback? onCaptionTap;
  final VoidCallback? onCheckIn;
  final VoidCallback? onScoreTap;
  final VoidCallback? onModeTap;
  final VoidCallback? onBodyTap;
  final ValueChanged<HomeBodyPin>? onPinTap;

  @override
  State<HomeBodyHero> createState() => _HomeBodyHeroState();
}

class _HomeBodyHeroState extends State<HomeBodyHero>
    with SingleTickerProviderStateMixin {
  static const double _maxTextScale = 1.15;

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: AppMotion.bodyHeroIntro,
  );
  final ValueNotifier<double> _yaw = ValueNotifier(0);
  late final Animation<double> _glowIn = _intro.drive(
    CurveTween(curve: AppMotion.bodyHeroGlowIn),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _yaw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final layout = HomeBodyLayout(constraints.maxWidth);
          return SizedBox(
            height: layout.height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: FadeTransition(
                      opacity: _glowIn,
                      child: HomeBodyGlow(layout: layout),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: layout.body,
                  child: Semantics(
                    button: true,
                    label: 'Muscle recovery',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onBodyTap,
                      child: HomeBodyFigure(
                        mesh: widget.mesh,
                        statuses: widget.statuses,
                        yaw: _yaw,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: HomeBodyScore(
                    percent: widget.percent,
                    isEmpty: widget.isEmpty,
                    mode: widget.mode,
                    scoreWidth: layout.scoreWidth,
                    meterWidth: layout.meterWidth,
                    noteWidth: layout.noteWidth,
                    needsCheckIn: widget.needsCheckIn,
                    caption: widget.caption,
                    onCaptionTap: widget.onCaptionTap,
                    onCheckIn: widget.onCheckIn,
                    onScoreTap: widget.onScoreTap,
                    onModeTap: widget.onModeTap,
                  ),
                ),
                for (final (order, data) in widget.pins.indexed)
                  _positionedPin(layout, data, order),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _positionedPin(
    HomeBodyLayout layout,
    HomeBodyPinData data,
    int order,
  ) {
    final dot = layout.dotOf(data.pin);
    final center = layout.pinCenterOf(data.pin);
    final isLeft = layout.isLeft(data.pin);
    return Positioned(
      key: ValueKey(data.pin),
      left: isLeft ? 0 : dot.dx,
      right: isLeft ? layout.width - dot.dx : 0,
      top: center - HomeBodyLayout.pinHeight / 2,
      height: HomeBodyLayout.pinHeight,
      child: HomeBodyPinRow(
        data: data,
        isLeft: isLeft,
        dotRise: dot.dy - center,
        intro: _intro,
        order: order,
        yaw: _yaw,
        shiftOf: (yaw) => layout.dotShiftOf(data.pin, yaw),
        onTap: () => widget.onPinTap?.call(data.pin),
      ),
    );
  }
}
