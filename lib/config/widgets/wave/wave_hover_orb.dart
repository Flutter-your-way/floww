import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';

class WaveHoverOrb extends StatefulWidget {
  const WaveHoverOrb({
    super.key,
    required this.speaking,
    this.listening = false,
  });

  final bool speaking;
  final bool listening;

  @override
  State<WaveHoverOrb> createState() => _WaveHoverOrbState();
}

class _WaveHoverOrbState extends State<WaveHoverOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: AppMotion.onboardingOrbBob,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && _bob.isAnimating) {
      _bob.stop();
    } else if (!still && !_bob.isAnimating) {
      _bob.repeat(reverse: true);
    }
  }

  double get _scale => widget.speaking
      ? AppMotion.onboardingOrbSpeakScale
      : widget.listening
      ? AppMotion.onboardingOrbListenScale
      : 1;

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.s72,
      height: AppSizes.s72,
      child: AnimatedBuilder(
        animation: _bob,
        child: AnimatedScale(
          scale: _scale,
          duration: AppMotion.onboardingOrbGrow,
          curve: AppMotion.onboardingOrbGrowCurve,
          child: WaveAvatarBadge(
            size: AppSizes.s52,
            speaking: widget.speaking,
            listening: widget.listening,
          ),
        ),
        builder: (context, child) {
          final rise = AppMotion.onboardingOrbBobCurve.transform(_bob.value);
          return Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                bottom: AppMotion.onboardingOrbBobRise * rise,
                child: child!,
              ),
            ],
          );
        },
      ),
    );
  }
}
