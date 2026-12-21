import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/widgets/wave/wave_hover_orb.dart';
import 'package:floww/config/widgets/wave/wave_speech_bubble.dart';

class WaveIntroBrief extends StatelessWidget {
  const WaveIntroBrief({
    super.key,
    required this.line,
    required this.playing,
    required this.visible,
    required this.onIntroDone,
    required this.child,
  });

  final String line;
  final bool playing;
  final bool visible;
  final VoidCallback onIntroDone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppCollapsibleSection(
          visible: visible,
          duration: AppMotion.waveIntroExit,
          collapseCurve: AppMotion.waveIntroExitCollapse,
          fadeOutCurve: AppMotion.waveIntroExitFade,
          child: _WaveIntroGreeting(
            line: line,
            playing: playing,
            onIntroDone: onIntroDone,
          ),
        ),
        _WaveIntroReveal(visible: !playing, child: child),
      ],
    );
  }
}

class _WaveIntroGreeting extends StatelessWidget {
  const _WaveIntroGreeting({
    required this.line,
    required this.playing,
    required this.onIntroDone,
  });

  final String line;
  final bool playing;
  final VoidCallback onIntroDone;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppSpacing.xl4),
        Center(child: WaveHoverOrb(speaking: playing)),
        const SizedBox(height: AppSpacing.xs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: RepaintBoundary(
            child: WaveSpeechBubble(
              text: line,
              animate: playing,
              onRevealed: onIntroDone,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl3),
      ],
    );
  }
}

class _WaveIntroReveal extends StatelessWidget {
  const _WaveIntroReveal({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible
            ? Offset.zero
            : const Offset(0, AppMotion.waveSheetContentRise),
        duration: AppMotion.onboardingBubbleIn,
        curve: AppMotion.onboardingBubbleInCurve,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: AppMotion.onboardingBubbleIn,
          curve: AppMotion.onboardingBubbleInCurve,
          child: child,
        ),
      ),
    );
  }
}
