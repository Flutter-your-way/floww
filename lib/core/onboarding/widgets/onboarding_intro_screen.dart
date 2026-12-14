import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_orb_palette.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/staggered_reveal_mixin.dart';
import 'package:floww/config/widgets/animations/step_reveal_item.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/effects/animated_orb.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/wave/wave_speech_bubble.dart';

class OnboardingIntroScreen extends StatefulWidget {
  const OnboardingIntroScreen({
    super.key,
    required this.onStart,
    required this.onBack,
  });

  static const String eyebrow = 'Welcome to FLOWW';
  static const String title = "Hi, I'm WAVE";
  static const String message =
      "Your AI coach. I'll guide you from here and build a plan around your body, your training and your food.";
  static const String startLabel = "Let's begin";

  final VoidCallback onStart;
  final VoidCallback onBack;

  @override
  State<OnboardingIntroScreen> createState() => _OnboardingIntroScreenState();
}

class _OnboardingIntroScreenState extends State<OnboardingIntroScreen>
    with SingleTickerProviderStateMixin, StaggeredRevealMixin {
  static const double _orbBoxSize = AppSizes.s200;
  static const double _orbSize = AppSizes.s280;

  @override
  int get revealCount => 4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppGradientTokens.analysisBackground,
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomHeader(onBackPressed: widget.onBack),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: AppSpacing.xl4),
                      StepRevealItem(
                        presence: presence(0),
                        child: Center(
                          child: SizedBox.square(
                            dimension: _orbBoxSize,
                            child: OverflowBox(
                              maxWidth: _orbSize,
                              maxHeight: _orbSize,
                              child: const AnimatedOrb(
                                size: _orbSize,
                                palette: AppOrbPalette.flow,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.xl4),
                      StepRevealItem(
                        presence: presence(1),
                        child: Column(
                          children: [
                            Text(
                              OnboardingIntroScreen.eyebrow.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: AppTypography.labelLargeMedium.copyWith(
                                color: colors.primary,
                              ),
                            ),
                            SizedBox(height: AppSpacing.md),
                            Text(
                              OnboardingIntroScreen.title,
                              textAlign: TextAlign.center,
                              style: AppTypography.heading1,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                      StepRevealItem(
                        presence: presence(2),
                        child: WaveSpeechBubble(
                          text: OnboardingIntroScreen.message,
                          animate: !MediaQuery.disableAnimationsOf(context),
                          revealPerWord: AppMotion.onboardingRevealPerWord,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),
              StepRevealItem(
                presence: presence(3),
                child: CustomButton(
                  text: OnboardingIntroScreen.startLabel,
                  onPressed: widget.onStart,
                ),
              ),
              SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
