import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/config/widgets/wave/wave_streaming_text.dart';

import '../providers/onboarding_wave_provider.dart';

class OnboardingWaveHover extends StatelessWidget {
  const OnboardingWaveHover({super.key});

  @override
  Widget build(BuildContext context) {
    final wave = context.watch<OnboardingWaveProvider>();
    final line = wave.line;

    return IgnorePointer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.xl3),
              child: OnboardingWaveBubble(line: line, turn: wave.turn),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          OnboardingWaveFloat(
            speaking: wave.isThinking || line != null,
            turn: wave.turn,
          ),
        ],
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
        alignment: Alignment.bottomRight,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(
          alignment: Alignment.bottomRight,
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
          : _GlassBubble(key: ValueKey(turn), text: line),
    );
  }
}

class _GlassBubble extends StatelessWidget {
  const _GlassBubble({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const radius = BorderRadius.only(
      topLeft: Radius.circular(AppRadius.xl),
      topRight: Radius.circular(AppRadius.xl),
      bottomLeft: Radius.circular(AppRadius.xl),
      bottomRight: Radius.circular(AppSizes.s6),
    );

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: AppGlass.blurSigmaLight,
          sigmaY: AppGlass.blurSigmaLight,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.textPrimary.withValues(
              alpha: AppOpacity.waveGlassFill,
            ),
            borderRadius: radius,
            border: Border.all(
              color: colors.primary.withValues(
                alpha: AppOpacity.waveGlassBorder,
              ),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
            child: WaveStreamingText(
              text: text,
              animate: true,
              style: AppTypography.bodyMediumSemiBold.copyWith(
                color: colors.textPrimary,
                shadows: [Shadow(color: colors.scrim, blurRadius: AppSizes.s8)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingWaveFloat extends StatefulWidget {
  const OnboardingWaveFloat({
    super.key,
    required this.speaking,
    required this.turn,
  });

  final bool speaking;
  final int turn;

  @override
  State<OnboardingWaveFloat> createState() => _OnboardingWaveFloatState();
}

class _OnboardingWaveFloatState extends State<OnboardingWaveFloat>
    with TickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: AppMotion.onboardingOrbBob,
  );

  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppMotion.onboardingOrbPop,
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

  @override
  void didUpdateWidget(covariant OnboardingWaveFloat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.turn != oldWidget.turn) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _bob.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orb = WaveAvatarBadge(size: AppSizes.s52, speaking: widget.speaking);

    return SizedBox(
      width: AppSizes.s60,
      height: AppSizes.s80,
      child: AnimatedBuilder(
        animation: Listenable.merge([_bob, _pop]),
        child: orb,
        builder: (context, child) {
          final rise = AppMotion.onboardingOrbBobCurve.transform(_bob.value);
          final pop =
              1 +
              (AppMotion.onboardingOrbPopScale - 1) *
                  math.sin(math.pi * _pop.value);
          return Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                bottom: AppSizes.s12 + AppMotion.onboardingOrbBobRise * rise,
                child: Transform.scale(scale: pop, child: child),
              ),
            ],
          );
        },
      ),
    );
  }
}
