import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/effects/bottom_action_scrim.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/sheets/app_confirm_sheet.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_age_stop_screen.dart';
import '../widgets/onboarding_analysis_screen.dart';
import '../widgets/onboarding_blueprint_screen.dart';
import '../widgets/onboarding_chapter_progress.dart';
import '../widgets/onboarding_intro_screen.dart';
import '../widgets/onboarding_question_renderer.dart';
import '../widgets/onboarding_top_bleed_clipper.dart';
import '../widgets/onboarding_wave_hover.dart';
import 'package:floww/config/constants/app_icons.dart';

class OnboardingQuestionView extends StatefulWidget {
  const OnboardingQuestionView({super.key});

  @override
  State<OnboardingQuestionView> createState() => _OnboardingQuestionViewState();
}

class _OnboardingQuestionViewState extends State<OnboardingQuestionView> {
  late PageController _pageController;
  bool _introHidden = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue(OnboardingProvider provider) async {
    final completed = await provider.nextQuestion(_pageController);
    if (completed && mounted) {
      NavigationService.instance.pushAndRemoveUntil(AppRouter.connectWearables);
      return;
    }
    final pushback = provider.pendingPushback;
    if (pushback == null || !mounted) return;
    final choice = await AppConfirmSheet.show(
      context,
      title: 'Quick check',
      message: pushback.message,
      confirmLabel: pushback.waveLabel,
      alternateLabel: pushback.ownLabel,
      icon: AppIcons.info,
    );
    if (!mounted) return;
    if (choice == null) {
      provider.dismissPushback();
      return;
    }
    final proceed = provider.resolvePushback(
      acceptWave: choice == AppConfirmChoice.confirm,
    );
    if (proceed) await _handleContinue(provider);
  }

  Future<void> _closeUnderage(OnboardingProvider provider) async {
    if (await provider.closeUnderageAccount() && mounted) {
      context.read<FlowModeController>().clearAccountMode();
      NavigationService.instance.pushAndRemoveUntil(AppRouter.accountSetup);
    }
  }

  void _handleBack(OnboardingProvider provider) {
    if (provider.isAgeBlocked) {
      provider.dismissAgeBlock();
      return;
    }
    if (provider.isOnIntro) {
      _confirmLogOut();
    } else if (provider.currentPhaseIndex == 0 &&
        provider.currentQuestionIndex == 0) {
      FocusScope.of(context).unfocus();
      provider.returnToIntro();
    } else {
      provider.previousQuestion(_pageController);
    }
  }

  Future<void> _confirmLogOut() async {
    final authViewModel = context.read<AuthViewModel>();
    if (authViewModel.isSigningOut) return;
    final choice = await AppConfirmSheet.show(
      context,
      title: authViewModel.logOutTitle,
      message: authViewModel.logOutMessage,
      confirmLabel: authViewModel.logOutLabel,
      alternateLabel: authViewModel.cancelLabel,
      icon: AppIcons.logout,
      isDestructive: true,
    );
    if (choice != AppConfirmChoice.confirm) return;
    if (await authViewModel.signOut() && mounted) {
      context.read<FlowModeController>().clearAccountMode();
      NavigationService.instance.pushAndRemoveUntil(AppRouter.accountSetup);
    }
  }

  @override
  Widget build(BuildContext context) {
    // We provide the OnboardingProvider here, though it could also be provided higher up in the app routing.
    return ChangeNotifierProvider(
      create: (context) {
        final health = context.read<HealthProvider?>();
        return OnboardingProvider(
          prefillLoader: health?.prefill,
          healthSourceName: health?.sourceName,
        );
      },
      child: Scaffold(
        body: Consumer<OnboardingProvider>(
          builder: (context, provider, child) {
            final bottomReserve =
                AppSizes.s56 +
                AppSpacing.xl +
                MediaQuery.paddingOf(context).bottom;
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _handleBack(provider);
              },
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: AppBackground(child: SizedBox.shrink()),
                  ),
                  Positioned.fill(
                    child: AnimatedSlide(
                      offset: provider.isOnIntro
                          ? const Offset(1, 0)
                          : Offset.zero,
                      duration: _slideDuration(context),
                      curve: AppMotion.onboardingPageTurnCurve,
                      child: ExcludeFocus(
                        excluding: provider.isOnIntro,
                        child: Stack(
                          children: [
                            SafeArea(
                              bottom: false,
                              left: false,
                              right: false,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xl,
                                ),
                                child: Column(
                                  children: [
                                    CustomHeader(
                                      title: provider.chapterTitle,
                                      onBackPressed: () =>
                                          _handleBack(provider),
                                    ),
                                    SizedBox(height: AppSpacing.xl),
                                    OnboardingChapterProgress(
                                      chapterCount: provider.chapterCount,
                                      chapter: provider.chapterIndex,
                                      progress: provider.chapterProgress,
                                    ),
                                    SizedBox(height: AppSpacing.xl5),
                                    ChangeNotifierProvider.value(
                                      value: provider.wave,
                                      child: const OnboardingWaveHover(),
                                    ),
                                    SizedBox(height: AppSpacing.xl4),
                                    Expanded(
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                            child: ClipRect(
                                              clipper:
                                                  const OnboardingTopBleedClipper(
                                                    AppSpacing.xl4,
                                                  ),
                                              child: PageView.builder(
                                                clipBehavior: Clip.none,
                                                controller: _pageController,
                                                physics:
                                                    const NeverScrollableScrollPhysics(), // Only move via buttons
                                                // We flatten all active phases into a single continuous list of questions for the PageView
                                                itemCount: provider.activePhases
                                                    .fold<int>(
                                                      0,
                                                      (sum, phase) =>
                                                          sum +
                                                          phase
                                                              .questions
                                                              .length,
                                                    ),
                                                itemBuilder: (context, index) {
                                                  if (!provider.hasLeftIntro) {
                                                    return const SizedBox.shrink();
                                                  }
                                                  // Find which phase and question this global index corresponds to
                                                  int accumulated = 0;
                                                  for (var phase
                                                      in provider
                                                          .activePhases) {
                                                    if (index <
                                                        accumulated +
                                                            phase
                                                                .questions
                                                                .length) {
                                                      final question =
                                                          phase
                                                              .questions[index -
                                                              accumulated];
                                                      return OnboardingQuestionRenderer(
                                                        question: question,
                                                      );
                                                    }
                                                    accumulated +=
                                                        phase.questions.length;
                                                  }
                                                  return const SizedBox.shrink();
                                                },
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: bottomReserve),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: BottomActionScrim(
                                height:
                                    MediaQuery.paddingOf(context).bottom +
                                    AppSizes.s72 +
                                    context.sizes.bottomScrimExtra,
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xl,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (provider.submitError != null) ...[
                                      Text(
                                        provider.submitError!,
                                        textAlign: TextAlign.center,
                                        style: context.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: context.colors.destructive,
                                            ),
                                      ),
                                      SizedBox(height: AppSpacing.lg),
                                    ],
                                    // Bottom Navigation
                                    CustomButton(
                                      text: "Continue",
                                      isLoading: provider.isSubmitting,
                                      // Disable button if answer is missing
                                      onPressed: provider.canContinue
                                          ? () => _handleContinue(provider)
                                          : null,
                                    ),
                                    SizedBox(
                                      height:
                                          MediaQuery.paddingOf(context).bottom +
                                          AppSpacing.xl,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: ListenableBuilder(
                      listenable: provider.wave,
                      builder: (context, _) => provider.wave.line == null
                          ? const SizedBox.shrink()
                          : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: provider.wave.skip,
                            ),
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedSlide(
                      offset: provider.isOnIntro
                          ? Offset.zero
                          : const Offset(-1, 0),
                      duration: _slideDuration(context),
                      curve: AppMotion.onboardingPageTurnCurve,
                      onEnd: () {
                        if (!mounted) return;
                        setState(() => _introHidden = !provider.isOnIntro);
                      },
                      child: IgnorePointer(
                        ignoring: !provider.isOnIntro,
                        child: ExcludeFocus(
                          excluding: !provider.isOnIntro,
                          child: provider.isOnIntro || !_introHidden
                              ? OnboardingIntroScreen(
                                  onStart: provider.startQuestions,
                                  onBack: () => _handleBack(provider),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: AppMotion.analysisScreen,
                      switchInCurve: AppMotion.analysisCurve,
                      switchOutCurve: AppMotion.analysisCurve,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(
                            begin: AppMotion.analysisExitScale,
                            end: 1,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: _fullScreenStep(provider),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Duration _slideDuration(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : AppMotion.onboardingPageTurn;

  Widget _fullScreenStep(OnboardingProvider provider) {
    if (provider.isAgeBlocked) {
      return OnboardingAgeStopScreen(
        key: const ValueKey('onboarding-age-stop'),
        isClosing: provider.isClosingAccount,
        error: provider.closeAccountError,
        onWrongDate: provider.dismissAgeBlock,
        onClose: () => _closeUnderage(provider),
      );
    }
    final analysis = provider.analysis;
    if (provider.isOnBlueprint && analysis != null) {
      return OnboardingBlueprintScreen(
        key: const ValueKey('onboarding-blueprint'),
        title: provider.blueprintTitle,
        analysis: analysis,
        program: provider.blueprintProgram,
        targets: provider.blueprintTargets,
        onAdjustTarget: provider.adjustTarget,
        showsLearningLine: provider.showsLearningLine,
        doctorNote: provider.doctorNote,
        isSubmitting: provider.isSubmitting,
        error: provider.submitError,
        onEnter: () => _handleContinue(provider),
      );
    }
    if (provider.isOnAnalysis) {
      return OnboardingAnalysisScreen(
        key: const ValueKey('onboarding-analysis'),
        title: provider.currentQuestion.title,
        steps: provider.analysisSteps,
        error: provider.isAnalyzing ? null : provider.analysisError,
        onRetry: () => provider.analyzeProfile(_pageController),
        onBack: () => _handleBack(provider),
      );
    }
    return const SizedBox.shrink(key: ValueKey('onboarding-questions'));
  }
}
