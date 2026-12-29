import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/workout/widgets/flame_painter.dart';

class WorkoutStreakFlame extends StatefulWidget {
  const WorkoutStreakFlame({super.key, required this.size});

  final double size;

  @override
  State<WorkoutStreakFlame> createState() => _WorkoutStreakFlameState();
}

class _WorkoutStreakFlameState extends State<WorkoutStreakFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.dayFireGlow,
  );
  late final CurvedAnimation _glow = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.dayFireGlowCurve,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gradients = context.gradients;

    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _glow,
          builder: (context, child) => CustomPaint(
            painter: FlamePainter(
              outerGradient: gradients.dayFire,
              middleGradient: gradients.dayFireMiddle,
              coreGradient: gradients.dayFireCore,
              glowColor: colors.destructive.withValues(
                alpha: lerpDouble(
                  AppOpacity.dayFireGlowMin,
                  AppOpacity.dayFireGlowMax,
                  _glow.value,
                ),
              ),
              glowBlur: lerpDouble(AppSizes.s4, AppSizes.s10, _glow.value)!,
            ),
          ),
        ),
      ),
    );
  }
}
