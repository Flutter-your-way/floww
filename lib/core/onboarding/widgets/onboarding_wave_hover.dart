import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/widgets/wave/wave_hover_orb.dart';
import 'package:floww/config/widgets/wave/wave_speech_bubble.dart';

import '../providers/onboarding_wave_provider.dart';

class OnboardingWaveHover extends StatelessWidget {
  const OnboardingWaveHover({super.key});

  @override
  Widget build(BuildContext context) {
    final wave = context.watch<OnboardingWaveProvider>();
    return IgnorePointer(
      child: Center(
        child: WaveHoverOrb(
          speaking: wave.isSpeaking,
          listening: wave.isListening,
        ),
      ),
    );
  }
}

class OnboardingWaveBubble extends StatelessWidget {
  const OnboardingWaveBubble({
    super.key,
    required this.line,
    required this.turn,
  });

  final String? line;
  final int turn;

  @override
  Widget build(BuildContext context) {
    final line = this.line;
    return AnimatedSwitcher(
      duration: AppMotion.onboardingBubbleIn,
      reverseDuration: AppMotion.onboardingBubbleOut,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(
          alignment: Alignment.topCenter,
          scale: Tween<double>(begin: AppMotion.onboardingBubbleScale, end: 1)
              .animate(
                CurvedAnimation(
                  parent: animation,
                  curve: AppMotion.onboardingBubbleInCurve,
                  reverseCurve: AppMotion.onboardingBubbleOutCurve,
                ),
              ),
          child: child,
        ),
      ),
      child: line == null
          ? const SizedBox.shrink(key: ValueKey('wave-bubble-empty'))
          : WaveSpeechBubble(
              key: ValueKey(turn),
              text: line,
              revealPerWord: AppMotion.onboardingRevealPerWord,
            ),
    );
  }
}
