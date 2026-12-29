import 'package:flutter/animation.dart';

import 'package:floww/config/constants/app_sizes.dart';

class AppMotion {
  AppMotion._();

  static const Duration press = Duration(milliseconds: 120);
  static const Duration splashHold = Duration(milliseconds: 600);
  static const Duration splashLogoIn = Duration(milliseconds: 550);
  static const Duration splashStartLimit = Duration(milliseconds: 120);
  static const Duration splashPageLimit = Duration(milliseconds: 400);
  static const Duration splashReducedFade = Duration(milliseconds: 420);
  static const Duration steadyFrame = Duration(milliseconds: 24);
  static const int steadyFrameCount = 3;
  static const Interval splashBackdropIn = Interval(
    0,
    0.7,
    curve: Curves.easeInOut,
  );
  static const Interval splashMarkFade = Interval(
    0.05,
    0.5,
    curve: Curves.easeOut,
  );
  static const Interval splashMarkGrow = Interval(
    0.05,
    0.9,
    curve: Cubic(0.16, 1, 0.3, 1),
  );
  static const double splashMarkStartScale = 0.72;
  static const Interval splashGlowIn = Interval(
    0.25,
    1,
    curve: Curves.easeInOutSine,
  );
  static const double splashGlowOpacity = 0.5;
  static const Duration splashExit = Duration(milliseconds: 650);
  static const Interval splashZoomDip = Interval(
    0,
    0.26,
    curve: Curves.easeInOut,
  );
  static const double splashZoomDipScale = 0.88;
  static const Interval splashZoom = Interval(
    0.24,
    1,
    curve: Curves.easeInQuad,
  );
  static const Interval splashZoomRim = Interval(
    0.3,
    0.6,
    curve: Curves.easeOut,
  );
  static const double splashPageStartScale = 1.14;
  static const Interval splashPageSettle = Interval(
    0.55,
    1,
    curve: Curves.easeOutCubic,
  );
  static const Interval splashZoomReveal = Interval(
    0.6,
    0.95,
    curve: Curves.easeInOut,
  );
  static const Duration premiumCrownPulse = Duration(milliseconds: 2400);
  static const double premiumCrownScale = 1.1;
  static const double premiumCrownTilt = 0.03;
  static const Duration scrubHold = Duration(milliseconds: 160);
  static const double tooltipStartScale = 0.94;
  static const Duration expand = Duration(milliseconds: 280);
  static const Duration expandSoft = Duration(milliseconds: 460);
  static const Duration expandGentle = Duration(milliseconds: 560);
  static const Curve expandGentleCurve = Curves.easeInOutCubic;
  static const Curve expandGentleFade = Interval(
    0.15,
    0.85,
    curve: Curves.easeInOut,
  );
  static const Duration pressGentle = Duration(milliseconds: 200);
  static const Duration fast = Duration(milliseconds: 480);
  static const Duration medium = Duration(milliseconds: 720);
  static const Duration timerTick = Duration(seconds: 1);
  static const Duration modeShift = Duration(milliseconds: 900);
  static const Duration notice = Duration(milliseconds: 4000);
  static const Duration profileAnalysis = Duration(milliseconds: 5600);
  static const Duration analysisScreen = Duration(milliseconds: 640);
  static const Duration analysisStep = Duration(milliseconds: 420);
  static const Curve analysisCurve = Curves.easeOutCubic;
  static const Interval analysisTitleIn = Interval(
    0.08,
    0.2,
    curve: Curves.easeOutCubic,
  );
  static const double analysisStepsStart = 0.16;
  static const double analysisStepsEnd = 0.9;
  static const double analysisStepRevealSpan = 0.1;
  static const double analysisStepRevealStagger = 0.03;
  static const double analysisRise = AppSizes.s12;
  static const double analysisExitScale = 1.04;

  static const Duration permissionPromptDelay = Duration(milliseconds: 900);

  static const Duration blueprintScore = Duration(milliseconds: 1600);
  static const Duration blueprintScoreDelay = Duration(milliseconds: 420);
  static const Curve blueprintScoreCurve = Curves.easeOutCubic;

  static const Curve enter = Curves.easeOutQuart;
  static const Curve expandCurve = Curves.easeOutCubic;
  static const Curve collapseCurve = Curves.easeInCubic;
  static const double pressScale = 0.98;
  static const double halfTurn = 0.5;
  static const double quarterTurn = 0.25;
  static const Curve pop = Curves.easeOutBack;
  static const Curve fadeIn = Interval(0, 0.6, curve: Curves.easeOut);

  static const double slideDistance = AppSizes.s32;
  static const double slideDistanceSmall = AppSizes.s12;
  static const double slideDistanceTab = AppSizes.s24;

  static const Duration stepper = Duration(milliseconds: 260);
  static const Curve stepperCurve = Cubic(0.2, 1, 0.3, 1);
  static const Curve stepperExitCurve = Curves.easeIn;
  static const double stepperSlide = 0.6;
  static const double periodContentSlide = 0.18;
  static const double stepperScale = 0.88;
  static const double stepperPressScale = 0.86;
  static const Duration stepperRepeat = Duration(milliseconds: 90);
  static const Duration holdRepeatStart = Duration(milliseconds: 220);
  static const Duration holdRepeatMin = Duration(milliseconds: 35);
  static const double holdRepeatAcceleration = 0.86;

  static const Duration cardSwap = Duration(milliseconds: 520);
  static const Duration cardSwapOut = Duration(milliseconds: 220);
  static const Curve cardSwapCurve = Cubic(0.2, 1, 0.3, 1);
  static const Curve cardSwapOutCurve = Curves.easeIn;
  static const double cardSwapScale = 0.94;
  static const double cardSwapRise = 0.04;
  static const double pausedOpacity = 0.45;

  static const Duration segment = Duration(milliseconds: 460);
  static const Duration segmentLabel = Duration(milliseconds: 320);
  static const Curve segmentCurve = Cubic(0.2, 1, 0.3, 1);
  static const double segmentStretch = 0.14;
  static const Duration paywallSwitch = Duration(milliseconds: 640);
  static const Curve paywallSwitchCurve = Cubic(0.32, 0.72, 0, 1);
  static const Interval paywallPriceFadeIn = Interval(
    0.12,
    0.6,
    curve: Curves.easeOut,
  );
  static const Interval paywallPriceFadeOut = Interval(
    0.72,
    1,
    curve: Curves.easeIn,
  );
  static const Duration premiumWelcome = Duration(milliseconds: 4200);
  static const Duration premiumWelcomeEnter = Duration(milliseconds: 360);
  static const Duration premiumConfetti = Duration(milliseconds: 2600);
  static const Duration premiumAmbient = Duration(milliseconds: 3200);
  static const Curve premiumCardCurve = Cubic(0.16, 1, 0.3, 1);
  static const Interval premiumOrbIn = Interval(0, 0.22);
  static const Interval premiumTitleIn = Interval(0.12, 0.3);
  static const Interval premiumMessageIn = Interval(0.17, 0.36);
  static const Interval premiumCardIn = Interval(0.22, 0.5);
  static const Interval premiumUnlockLabelIn = Interval(0.5, 0.62);
  static const Interval premiumActionIn = Interval(0.88, 1);
  static const double premiumCardLanding = 0.42;
  static const Interval premiumSheenSweep = Interval(
    0,
    0.42,
    curve: Curves.easeInOutCubic,
  );
  static const double premiumUnlockStart = 0.56;
  static const double premiumUnlockStagger = 0.05;
  static const double premiumUnlockSpan = 0.11;
  static const double premiumUnlockPoint = 0.55;
  static const double premiumOrbStartScale = 0.4;
  static const double premiumCardTurn = 1.35;
  static const double premiumCardStartScale = 0.55;
  static const double premiumCardPerspective = 0.0012;
  static const double premiumRise = AppSizes.s24;
  static const double premiumFloat = AppSizes.s6;
  static const double premiumChipStartScale = 0.82;
  static const double premiumIconPopScale = 1.35;
  static const Duration segmentTagFlash = Duration(milliseconds: 5000);
  static const Interval segmentTagIn = Interval(
    0.08,
    0.19,
    curve: Cubic(0.2, 1, 0.3, 1),
  );
  static const Interval segmentTagOut = Interval(
    0.89,
    1,
    curve: Curves.easeInOutCubic,
  );
  static const double segmentTagRise = AppSizes.s20;
  static const double segmentTagScale = 0.92;

  static const Duration composerGrow = Duration(milliseconds: 240);
  static const Curve composerGrowCurve = Cubic(0.2, 1, 0.3, 1);

  static const Duration waveThinkingShimmer = Duration(milliseconds: 1600);
  static const Duration waveThinkingStep = Duration(milliseconds: 1900);
  static const Duration wavePlanBuildStep = Duration(milliseconds: 1000);
  static const Duration wavePlanBuildMapping = Duration(milliseconds: 2200);
  static const Duration wavePlanBuildDone = Duration(milliseconds: 700);
  static const Duration wavePlanBuildTile = Duration(milliseconds: 1500);
  static const double wavePlanBuildTileSpan = 0.4;
  static const double wavePlanBuildTileScale = 0.7;
  static const Duration wavePlanBuildPoll = Duration(milliseconds: 80);
  static const Duration waveThinkingSwap = Duration(milliseconds: 360);
  static const Duration waveThinkingBreath = Duration(milliseconds: 1400);
  static const Curve waveThinkingBreathCurve = Curves.easeInOutSine;
  static const double waveThinkingBreathScale = 0.84;
  static const double waveThinkingBreathOpacity = 0.55;
  static const double waveThinkingRise = 0.5;

  static const Duration waveRevealPerWord = Duration(milliseconds: 34);
  static const Duration waveRevealMin = Duration(milliseconds: 450);
  static const Duration waveRevealMax = Duration(milliseconds: 4200);
  static const Duration waveRevealGrace = Duration(milliseconds: 1200);
  static const double waveRevealFadeWords = 4;
  static const Duration waveRevealGrow = Duration(milliseconds: 260);
  static const Curve waveRevealGrowCurve = Curves.easeOutCubic;
  static const Duration waveChunkGap = Duration(milliseconds: 420);
  static const Duration waveIntroHold = Duration(milliseconds: 3500);
  static const Duration waveIntroExit = Duration(milliseconds: 720);
  static const Curve waveIntroExitFade = Interval(
    0.55,
    1,
    curve: Curves.easeOut,
  );
  static const Curve waveIntroExitCollapse = Interval(
    0,
    0.65,
    curve: Curves.easeInOutCubic,
  );

  static const Duration waveSheetOpen = Duration(milliseconds: 620);
  static const Duration waveSheetClose = Duration(milliseconds: 340);
  static const Curve waveSheetOpenCurve = Cubic(0.16, 1, 0.3, 1);
  static const Curve waveSheetCloseCurve = Cubic(0.5, 0, 0.75, 0);
  static const double waveSheetOpenScale = 0.94;
  static const double waveSheetContentRise = 0.04;
  static const Duration waveSheetSnapBack = Duration(milliseconds: 280);
  static const Curve waveSheetSnapBackCurve = Curves.easeOutCubic;
  static const double waveSheetDismissFraction = 0.25;
  static const double waveSheetDismissVelocity = 700;
  static const Interval waveSheetHeaderIn = Interval(
    0.18,
    0.7,
    curve: Curves.easeOutCubic,
  );
  static const Interval waveSheetBodyIn = Interval(
    0.28,
    0.85,
    curve: Curves.easeOutCubic,
  );
  static const Interval waveSheetDockIn = Interval(
    0.38,
    1,
    curve: Curves.easeOutCubic,
  );

  static const Duration waveSuggestionsShow = Duration(milliseconds: 560);
  static const Duration waveSuggestionsHide = Duration(milliseconds: 420);
  static const Interval waveSuggestionsSize = Interval(
    0,
    0.6,
    curve: Curves.easeInOutCubic,
  );
  static const Curve waveSuggestionsChipCurve = Cubic(0.2, 1, 0.3, 1);
  static const double waveSuggestionsChipStart = 0.18;
  static const double waveSuggestionsStagger = 0.07;
  static const double waveSuggestionsSpan = 0.5;
  static const double waveSuggestionsRise = 0.6;
  static const double waveSuggestionsScale = 0.9;

  static const Duration waveRatingPop = Duration(milliseconds: 620);
  static const double waveRatingPeakScale = 1.4;
  static const double waveRatingSettleScale = 0.9;
  static const double waveRatingTilt = 0.045;
  static const double waveRatingRingStart = 0.5;
  static const double waveRatingRingEnd = 1.9;
  static const double waveRatingRingOpacity = 0.55;
  static const Interval waveRatingRing = Interval(
    0,
    0.7,
    curve: Curves.easeOutCubic,
  );

  static const Duration waveEnter = Duration(milliseconds: 620);
  static const Interval waveEnterSize = Interval(
    0,
    0.55,
    curve: Curves.easeInOutCubic,
  );
  static const Interval waveEnterFade = Interval(
    0.12,
    0.8,
    curve: Curves.easeOut,
  );
  static const Interval waveEnterRise = Interval(
    0.08,
    1,
    curve: Curves.easeOutQuart,
  );
  static const double waveEnterScale = 0.96;

  static const Duration waveVoiceEnter = Duration(milliseconds: 420);
  static const Curve waveVoiceEnterCurve = Cubic(0.2, 1, 0.3, 1);
  static const double waveVoiceEnterScale = 0.94;
  static const double waveVoiceEnterRise = 0.08;
  static const Duration waveVoiceRipple = Duration(milliseconds: 2400);
  static const Duration waveVoiceLevel = Duration(milliseconds: 140);
  static const int waveVoiceRippleCount = 3;
  static const double waveVoiceOrbBoost = 0.18;
  static const double waveVoiceRippleSpread = 0.75;
  static const double waveVoiceRippleIdle = 0.35;
  static const double waveVoiceRippleOpacity = 0.32;

  static const Duration tabSwitch = Duration(milliseconds: 420);
  static const Curve tabSwitchCurve = Curves.easeOutCubic;
  static const Curve tabSwitchExitCurve = Curves.easeInCubic;
  static const Curve tabSwitchSizeCurve = Curves.easeInOutCubic;
  static const Interval tabSwitchFadeIn = Interval(
    0.32,
    1,
    curve: Curves.easeOut,
  );
  static const Interval tabSwitchFadeOut = Interval(
    0,
    0.42,
    curve: Curves.easeIn,
  );
  static const double tabSwitchScale = 0.97;

  static const Duration popReveal = Duration(milliseconds: 560);
  static const Duration contentHeightHold = Duration(milliseconds: 700);
  static const Interval popRevealSize = Interval(
    0,
    0.55,
    curve: Curves.easeInOutCubic,
  );
  static const Interval popRevealScaleIn = Interval(
    0,
    1,
    curve: Curves.easeOutBack,
  );
  static const Interval popRevealScaleOut = Interval(
    0.55,
    1,
    curve: Curves.easeOutCubic,
  );
  static const Interval popRevealFadeIn = Interval(
    0,
    0.5,
    curve: Curves.easeOut,
  );
  static const Interval popRevealFadeOut = Interval(
    0.55,
    1,
    curve: Curves.easeOut,
  );
  static const double popRevealScale = 0.9;

  static const Duration staggerReveal = Duration(milliseconds: 1400);
  static const double staggerRevealStep = 0.09;
  static const double staggerRevealSpan = 0.4;

  static const Duration guideStartDelay = Duration(milliseconds: 900);
  static const Duration guideSectionDelay = Duration(milliseconds: 520);
  static const Duration guideEnter = Duration(milliseconds: 380);
  static const Duration guideExit = Duration(milliseconds: 260);
  static const Curve guideEnterCurve = Cubic(0.16, 1, 0.3, 1);
  static const double guideEnterScale = 0.96;
  static const Duration guideWelcome = Duration(milliseconds: 1100);
  static const double guideWelcomeOrbFrom = 0.4;
  static const Duration guideStep = Duration(milliseconds: 240);
  static const double guideCardRise = 0.18;
  static const Duration guideCardSettle = Duration(milliseconds: 200);
  static const Duration guideCardShrink = Duration(milliseconds: 160);
  static const Curve guideCardShrinkCurve = Curves.easeOutCubic;
  static const Duration guideCardGrow = Duration(milliseconds: 380);
  static const Curve guideCardGrowCurve = Curves.fastLinearToSlowEaseIn;
  static const double guideMovingScale = 0.86;
  static const Duration guideScroll = Duration(milliseconds: 560);
  static const Curve guideScrollCurve = Curves.easeInOutCubic;
  static const double guideSpringOmega = 11;
  static const double guideSpringRest = 0.2;
  static const double guideSpringMaxStep = 1 / 30;
  static const double guideScrollAlignment = 0.16;
  static const double guideScrollStep = 0.7;
  static const int guideScrollAttempts = 8;
  static const Duration guideLocatePoll = Duration(milliseconds: 120);
  static const int guideLocateAttempts = 10;
  static const int guideTargetWaits = 50;

  static const Duration tabReveal = Duration(milliseconds: 260);
  static const Curve tabRevealCurve = Curves.easeOutCubic;

  static const Duration workoutFinishMin = Duration(milliseconds: 1800);
  static const Duration workoutFinishHold = Duration(milliseconds: 1100);
  static const Duration workoutFinishPulse = Duration(milliseconds: 900);
  static const double workoutFinishRowStep = 0.14;
  static const double workoutFinishRowSpan = 0.42;
  static const double workoutFinishLoadingFill = 0.86;
  static const double workoutFinishRowRise = 0.4;

  static const Duration streakSweep = Duration(milliseconds: 1100);
  static const Curve streakSweepCurve = Curves.easeInOutCubic;

  static const Duration dayFireGlow = Duration(milliseconds: 1800);
  static const Curve dayFireGlowCurve = Curves.easeInOutSine;

  static const Duration goalChartReveal = Duration(milliseconds: 1100);
  static const Duration goalChartMorph = Duration(milliseconds: 420);
  static const Duration goalDotPulse = Duration(milliseconds: 1600);
  static const Curve goalChartCurve = Curves.easeOutCubic;
  static const Interval goalChartBubbleIn = Interval(
    0.7,
    1,
    curve: Curves.easeOut,
  );

  static const Duration chartRise = Duration(milliseconds: 1100);
  static const Curve chartRiseCurve = Curves.easeOutCubic;
  static const double chartRiseStep = 0.08;
  static const double chartRiseSpan = 0.55;
  static const double segmentFillStep = 0.18;
  static const double segmentFillSpan = 0.64;

  static const Duration spinnerReveal = Duration(milliseconds: 220);
  static const Duration spinnerRevealDelay = Duration(milliseconds: 120);
  static const Curve spinnerRevealCurve = Curves.easeOut;

  static const Duration placeholderPulse = Duration(milliseconds: 900);
  static const Curve placeholderPulseCurve = Curves.easeInOut;
  static const Duration imageReveal = Duration(milliseconds: 240);
  static const Curve imageRevealCurve = Curves.easeOut;

  static const Duration modeTransitionReduced = Duration(milliseconds: 900);
  static const Duration modeSettleDebounce = Duration(milliseconds: 250);
  static const Duration modeSettleRetry = Duration(milliseconds: 200);
  static const Duration modeBaselineQuiet = Duration(milliseconds: 2500);
  static const Duration modeTransitionCooldown = Duration.zero;
  static const Duration modeTransitionWatchdog = Duration(seconds: 12);
  static const Duration modeCelebration = Duration(milliseconds: 1800);
  static const Duration modeCelebrationHold = Duration(milliseconds: 1100);
  static const Duration modeToastIn = Duration(milliseconds: 420);
  static const Duration modeToastHold = Duration(milliseconds: 2200);
  static const Duration modeToastOut = Duration(milliseconds: 320);
  static const Curve modeToastInCurve = Cubic(0.16, 1, 0.3, 1);
  static const Curve modeToastOutCurve = Curves.easeInCubic;

  static const Duration onboardingReactTap = Duration(milliseconds: 150);
  static const Duration onboardingReactSettle = Duration(milliseconds: 900);
  static const Duration onboardingAiBudget = Duration(milliseconds: 2800);
  static const Duration onboardingRevealPerWord = Duration(milliseconds: 70);
  static const Duration onboardingReadPerWord = Duration(milliseconds: 80);
  static const Duration onboardingReadMin = Duration(milliseconds: 500);
  static const Duration onboardingReadMax = Duration(milliseconds: 1400);
  static const Duration onboardingSubtitleType = Duration(milliseconds: 45);
  static const Duration onboardingOptionsIn = Duration(milliseconds: 500);
  static const Duration onboardingPageTurn = Duration(milliseconds: 480);
  static const Curve onboardingPageTurnCurve = Curves.easeInOutCubic;
  static const Duration onboardingOrbBob = Duration(milliseconds: 2600);
  static const Curve onboardingOrbBobCurve = Curves.easeInOutSine;
  static const double onboardingOrbBobRise = AppSizes.s6;
  static const Duration onboardingOrbGrow = Duration(milliseconds: 600);
  static const Curve onboardingOrbGrowCurve = Curves.easeInOutCubic;
  static const double onboardingOrbListenScale = 1.04;
  static const double onboardingOrbSpeakScale = 1.1;
  static const Duration onboardingBubbleIn = Duration(milliseconds: 520);
  static const Duration onboardingBubbleOut = Duration(milliseconds: 280);
  static const Curve onboardingBubbleInCurve = Curves.easeOutQuart;
  static const Curve onboardingBubbleOutCurve = Curves.easeInCubic;
  static const double onboardingBubbleScale = 0.6;
  static const Duration onboardingTitleReturn = Duration(milliseconds: 720);
  static const Curve onboardingTitleReturnCurve = Interval(
    0.4,
    1,
    curve: Curves.easeOut,
  );
  static const Duration habitCheck = Duration(milliseconds: 340);
  static const Duration habitCheckOut = Duration(milliseconds: 220);
  static const Curve habitCheckPop = Cubic(0.16, 1.5, 0.3, 1);
  static const Interval habitStrikeIn = Interval(
    0.2,
    0.85,
    curve: Curves.easeOutCubic,
  );
  static const Interval habitFadeIn = Interval(0.1, 0.7, curve: Curves.easeOut);
  static const double habitCheckStartScale = 0.6;
  static const Duration sliderGlide = Duration(milliseconds: 380);
  static const Curve sliderGlideCurve = Curves.easeOutCubic;

  static const Curve modeImmerse = Curves.easeOutCubic;
  static const Curve modeRelease = Curves.easeInOutCubic;
  static const Curve modeBurst = Curves.easeOutExpo;

  static const Interval modeVeilIn = Interval(0, 0.12, curve: modeImmerse);
  static const Interval modeVeilOut = Interval(0.82, 1, curve: modeRelease);
  static const Interval modeContentOut = Interval(
    0.72,
    0.86,
    curve: Curves.easeIn,
  );
  static const Interval modeVisual = Interval(0.06, 0.74, curve: Curves.linear);
  static const Interval modeTitleIn = Interval(0.34, 0.6, curve: modeImmerse);
  static const Interval modeMessageIn = Interval(0.44, 0.7, curve: modeImmerse);
  static const double modeHoldPoint = 0.72;
  static const double modeThemeSwitchPoint = 0.62;
  static const double modeVeilOpacity = 0.96;
  static const double modeVeilBlurSigma = AppSizes.s18;
  static const double modeCopyRise = AppSizes.s12;
  static const double modeCopyScale = 0.94;
  static const double modeReleaseScale = 1.06;

  static const Duration bodyHeroIntro = Duration(milliseconds: 1900);
  static const Duration bodyHeroFill = Duration(milliseconds: 1500);
  static const Curve bodyHeroFillCurve = Interval(
    0.18,
    1,
    curve: Curves.easeInOutCubic,
  );
  static const double bodyHeroStartScale = 0.94;
  static const Interval bodyHeroGlowIn = Interval(
    0.12,
    0.6,
    curve: Curves.easeOut,
  );
  static const double bodyHeroMarkStart = 0.36;
  static const double bodyHeroMarkStep = 0.07;
  static const double bodyHeroMarkSpan = 0.24;
  static const double bodyHeroPinLag = 0.12;
  static const Duration anatomyIntro = Duration(milliseconds: 900);
  static const double anatomyIntroTurn = 0.9;
  static const Duration anatomyPulse = Duration(milliseconds: 1500);
  static const Curve anatomyPulseCurve = Curves.easeInOutSine;
  static const Duration anatomyFocus = Duration(milliseconds: 1400);
  static const Curve anatomyFocusCurve = Curves.easeInOutSine;
  static const Duration anatomyTether = Duration(milliseconds: 1800);
  static const double anatomyTurnPerPixel = 0.011;
  static const double anatomySpinSpeed = 0.55;
  static const Duration anatomyCloseUp = Duration(milliseconds: 950);
  static const Curve anatomyCloseUpCurve = Curves.easeInOutCubic;
  static const Duration anatomyCardSwap = Duration(milliseconds: 320);
  static const double anatomyCardSwapScale = 0.92;
  static const Curve sideThumbCurve = Curves.easeInOutCubic;
  static const Duration typeMenuOpen = Duration(milliseconds: 760);
  static const Duration typeMenuClose = Duration(milliseconds: 480);
  static const Duration typeMenuPickHold = Duration(milliseconds: 220);
  static const Duration typeMenuSelect = Duration(milliseconds: 260);
  static const Duration typeMenuSheen = Duration(milliseconds: 820);
  static const double typeMenuStartScale = 0.94;
  static const double typeMenuCardStartScale = 0.9;
  static const double typeMenuRowLead = 0.06;
  static const double typeMenuRowStart = 0.12;
  static const double typeMenuRowSpan = 0.62;
  static const double typeMenuRowRise = AppSizes.s12;
  static const double typeMenuDeckTravel = 0.55;
  static const double typeMenuCardTilt = 0.55;
  static const double typeMenuPerspective = 0.0012;
  static const double typeMenuKenBurns = 0.16;
  static const double typeMenuPickZoom = 0.05;
  static const double typeMenuBlurSigma = AppSizes.s20;
  static const double typeMenuBlurFloor = 0.01;
  static const double typeMenuGlowStartScale = 0.5;
  static const double typeMenuGlowHeightFactor = 1.6;
  static const Curve typeMenuCurve = Curves.easeOutCubic;
  static const Curve typeMenuSpring = Cubic(0.28, 1.46, 0.4, 1);
  static const Curve typeMenuFadeIn = Interval(0, 0.45, curve: Curves.easeOut);
  static const Curve typeMenuFadeOut = Interval(0.35, 1, curve: Curves.easeIn);
  static const Curve typeMenuPhotoCurve = Curves.easeOutCubic;
  static const Curve typeMenuBlurCurve = Interval(
    0,
    0.7,
    curve: Curves.easeInOutSine,
  );
  static const Curve typeMenuSelectCurve = Curves.easeOutCubic;
  static const Curve typeMenuSheenCurve = Curves.easeInOutCubic;
  static const Curve typeMenuChevronCurve = Curves.easeInOutCubic;
  static const Duration foodMenuOpen = Duration(milliseconds: 640);
  static const Duration foodMenuClose = Duration(milliseconds: 340);
  static const double foodMenuStep = 0.07;
  static const double foodMenuRiseSpan = 0.56;
  static const double foodMenuStretchDelay = 0.3;
  static const double foodMenuStretchSpan = 0.54;
  static const double foodMenuTurns = 0.25;
  static const Curve foodMenuRiseCurve = Curves.easeOutCubic;
  static const Curve foodMenuStretchCurve = Cubic(0.3, 1.2, 0.4, 1);
  static const Curve foodMenuCloseCurve = Curves.easeInOutSine;
  static const Duration unitMenu = Duration(milliseconds: 220);

  static const Duration unlockIntro = Duration(milliseconds: 2800);
  static const Duration unlockSettle = Duration(milliseconds: 120);
  static const Duration unlockSkip = Duration(milliseconds: 400);
  static const Curve unlockSkipCurve = Curves.easeOutCubic;
  static const Duration unlockBurst = Duration(milliseconds: 3400);
  static const Duration unlockExit = Duration(milliseconds: 280);
  static const Curve unlockExitCurve = Curves.easeInOut;
  static const Duration unlockClose = Duration(milliseconds: 320);
  static const double unlockCloseScale = 1.04;
  static const double unlockLand = 0.36;
  static const double unlockQueuedStart = 0.12;
  static const double unlockXpLand = 0.85;
  static const Interval unlockDim = Interval(0, 0.146, curve: Curves.easeOut);
  static const Interval unlockLight = Interval(
    0.137,
    0.326,
    curve: Curves.easeInOut,
  );
  static const Interval unlockTurn = Interval(
    0.086,
    0.583,
    curve: Cubic(0.2, 0.7, 0.2, 1),
  );
  static const Interval unlockGrow = Interval(
    0.103,
    0.446,
    curve: Cubic(0.2, 1.2, 0.4, 1),
  );
  static const Interval unlockGlow = Interval(
    0.223,
    0.514,
    curve: Curves.easeOut,
  );
  static const Interval unlockRing = Interval(
    0,
    0.28,
    curve: Curves.easeOutCubic,
  );
  static const double unlockConfettiStart = 0.1;
  static const Interval unlockBounce = Interval(0, 0.13);
  static const Interval unlockFlash = Interval(
    0,
    0.24,
    curve: Curves.easeOutCubic,
  );
  static const Interval unlockHeadlineIn = Interval(unlockLand, 0.514);
  static const Curve unlockHeadlineCurve = Cubic(0.2, 1.5, 0.4, 1);
  static const Interval unlockBadgeIn = Interval(
    0.446,
    0.583,
    curve: Curves.easeOutCubic,
  );
  static const Interval unlockMessageIn = Interval(
    0.489,
    0.626,
    curve: Curves.easeOutCubic,
  );
  static const Interval unlockXpIn = Interval(
    0.53,
    0.64,
    curve: Curves.easeOutCubic,
  );
  static const Interval unlockXpCount = Interval(0.55, unlockXpLand);
  static const Curve unlockXpReelCurve = Cubic(0.3, 0.6, 0.3, 1);
  static const Interval unlockXpDone = Interval(unlockXpLand, 1);
  static const Curve unlockXpPunchCurve = Curves.easeOutCubic;
  static const Interval unlockActionIn = Interval(
    0.86,
    1,
    curve: Curves.easeOutCubic,
  );
}
