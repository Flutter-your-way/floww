import 'dart:async';

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/core/wave/widgets/wave_shimmer_text.dart';

class WaveThinkingIndicator extends StatefulWidget {
  const WaveThinkingIndicator({super.key, required this.steps});

  final List<String> steps;

  @override
  State<WaveThinkingIndicator> createState() => _WaveThinkingIndicatorState();
}

class _WaveThinkingIndicatorState extends State<WaveThinkingIndicator> {
  Timer? _timer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(AppMotion.waveThinkingStep, (_) => _advance());
  }

  @override
  void didUpdateWidget(covariant WaveThinkingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_step >= widget.steps.length) _step = widget.steps.length - 1;
  }

  void _advance() {
    if (_step >= widget.steps.length - 1) return;
    setState(() => _step++);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.steps.isEmpty ? '' : widget.steps[_step];

    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const WaveBreathingOrb(),
          SizedBox(width: AppSpacing.md),
          Flexible(
            child: AnimatedSwitcher(
              duration: AppMotion.waveThinkingSwap,
              switchInCurve: AppMotion.enter,
              switchOutCurve: AppMotion.collapseCurve,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.centerLeft,
                children: [...previous, ?current],
              ),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, AppMotion.waveThinkingRise),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: WaveShimmerText(key: ValueKey(label), text: label),
            ),
          ),
        ],
      ),
    );
  }
}

class WaveBreathingOrb extends StatefulWidget {
  const WaveBreathingOrb({super.key, this.size = AppSizes.s24});

  final double size;

  @override
  State<WaveBreathingOrb> createState() => _WaveBreathingOrbState();
}

class _WaveBreathingOrbState extends State<WaveBreathingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.waveThinkingBreath,
  )..repeat(reverse: true);

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.waveThinkingBreathCurve,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity:
            AppMotion.waveThinkingBreathOpacity +
            (1 - AppMotion.waveThinkingBreathOpacity) * _curve.value,
        child: Transform.scale(
          scale:
              AppMotion.waveThinkingBreathScale +
              (1 - AppMotion.waveThinkingBreathScale) * _curve.value,
          child: child,
        ),
      ),
      child: WaveAvatarBadge(
        size: widget.size,
        speaking: true,
        contained: true,
      ),
    );
  }
}
