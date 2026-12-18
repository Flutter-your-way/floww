import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_orb_palette.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/effects/animated_orb.dart';
import 'package:floww/config/widgets/layout/fill_width_fit.dart';
import 'package:floww/config/widgets/theme/forced_theme_mode.dart';
import 'package:floww/config/widgets/theme/sheet_theme.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';
import 'package:floww/core/premium/view_models/premium_upgrade_view_model.dart';
import 'package:floww/core/premium/widgets/premium_confetti.dart';
import 'package:floww/core/premium/widgets/premium_member_card.dart';
import 'package:floww/core/premium/widgets/premium_unlock_chip.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class PremiumWelcomeView extends StatefulWidget {
  const PremiumWelcomeView({super.key, required this.viewModel, this.onAction});

  static const Alignment confettiOrigin = Alignment(0, -0.12);

  static Future<void> show({
    required BuildContext context,
    required PremiumUpgradeViewModel viewModel,
    VoidCallback? onAction,
  }) {
    final forcedMode = SheetTheme.forcedModeOf(context);

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: AppMotion.premiumWelcomeEnter,
      pageBuilder: (context, animation, secondaryAnimation) => SheetTheme(
        forcedMode: forcedMode,
        child: PremiumWelcomeView(viewModel: viewModel, onAction: onAction),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
            child: child,
          ),
    );
  }

  final PremiumUpgradeViewModel viewModel;
  final VoidCallback? onAction;

  @override
  State<PremiumWelcomeView> createState() => _PremiumWelcomeViewState();
}

class _PremiumWelcomeViewState extends State<PremiumWelcomeView>
    with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _confetti;
  late final AnimationController _ambient;
  late final Animation<double> _sheen;
  bool _landed = false;
  int _unlocked = 0;

  List<PremiumFeature> get _features => widget.viewModel.features;

  double _unlockStart(int index) =>
      AppMotion.premiumUnlockStart + index * AppMotion.premiumUnlockStagger;

  double _chipProgress(int index) =>
      ((_intro.value - _unlockStart(index)) / AppMotion.premiumUnlockSpan)
          .clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: AppMotion.premiumWelcome,
    )..addListener(_onIntroTick);
    _confetti = AnimationController(
      vsync: this,
      duration: AppMotion.premiumConfetti,
    );
    _ambient = AnimationController(
      vsync: this,
      duration: AppMotion.premiumAmbient,
    );
    _sheen = CurvedAnimation(
      parent: _ambient,
      curve: AppMotion.premiumSheenSweep,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _landed = true;
      _unlocked = _features.length;
      _intro.value = 1;
      return;
    }
    _intro.forward();
  }

  void _onIntroTick() {
    final value = _intro.value;
    if (!_landed && value >= AppMotion.premiumCardLanding) {
      _landed = true;
      HapticManager.heavy();
      _confetti.forward(from: 0);
      _ambient.repeat();
    }
    while (_unlocked < _features.length &&
        value >=
            _unlockStart(_unlocked) +
                AppMotion.premiumUnlockSpan * AppMotion.premiumUnlockPoint) {
      _unlocked++;
      HapticManager.selection();
    }
  }

  void _continue() {
    HapticManager.light();
    Navigator.of(context).pop();
    final onAction = widget.onAction;
    if (onAction != null) {
      onAction();
      return;
    }
    NavigationService.instance.pushReplacement(AppRouter.premium);
  }

  @override
  void dispose() {
    _intro.dispose();
    _confetti.dispose();
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final colors = context.colors;

    return Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: _intro,
        builder: (context, child) {
          final value = _intro.value;

          return Stack(
            fit: StackFit.expand,
            children: [
              const _WelcomeBackdrop(),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: FillWidthFit(
                          child: Column(
                            children: [
                              SizedBox(height: AppSpacing.xl5),
                              const Spacer(),
                              _WelcomeOrb(
                                progress: AppMotion.premiumOrbIn.transform(
                                  value,
                                ),
                                speaking: !_landed,
                              ),
                              SizedBox(height: AppSpacing.xl3),
                              _Rise(
                                progress: AppMotion.premiumTitleIn.transform(
                                  value,
                                ),
                                child: Text(
                                  viewModel.successTitle,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.heroTitle.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(height: AppSpacing.md),
                              _Rise(
                                progress: AppMotion.premiumMessageIn.transform(
                                  value,
                                ),
                                child: Text(
                                  viewModel.successMessage,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodyLargeMedium.copyWith(
                                    color: colors.textSubtle,
                                  ),
                                ),
                              ),
                              SizedBox(height: AppSpacing.xl3),
                              _CardEntrance(
                                progress: AppMotion.premiumCardIn.transform(
                                  value,
                                ),
                                ambient: _ambient,
                                child: PremiumMemberCard(
                                  brand: viewModel.memberCardBrand,
                                  name: viewModel.memberName,
                                  planLabel: viewModel.memberPlanLabel,
                                  sinceCaption: viewModel.memberSinceCaption,
                                  sinceLabel: viewModel.memberSinceLabel,
                                  sheen: _sheen,
                                ),
                              ),
                              SizedBox(height: AppSpacing.xl3),
                              _Rise(
                                progress: AppMotion.premiumUnlockLabelIn
                                    .transform(value),
                                child: Text(
                                  viewModel.unlockedTitle,
                                  style: AppTypography.bodyMediumSemiBold
                                      .copyWith(color: colors.textSecondary),
                                ),
                              ),
                              SizedBox(height: AppSpacing.lg),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: AppSpacing.md,
                                runSpacing: AppSpacing.md,
                                children: [
                                  for (var i = 0; i < _features.length; i++)
                                    PremiumUnlockChip(
                                      feature: _features[i],
                                      progress: _chipProgress(i),
                                    ),
                                ],
                              ),
                              const Spacer(),
                            ],
                          ),
                        ),
                      ),
                      _Rise(
                        progress: AppMotion.premiumActionIn.transform(value),
                        child: PillButton(
                          variant: PillButtonVariant.primary,
                          width: double.infinity,
                          height: AppSizes.s56,
                          label: viewModel.successActionLabel,
                          labelStyle: AppTypography.heading4SemiBold,
                          onPressed: value >= AppMotion.premiumActionIn.begin
                              ? _continue
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PremiumConfetti(
                animation: _confetti,
                origin: PremiumWelcomeView.confettiOrigin,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WelcomeBackdrop extends StatelessWidget {
  const _WelcomeBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ColoredBox(
        color: context.colors.backgroundPrimary.withValues(
          alpha: AppOpacity.guideWelcomeScrim,
        ),
      ),
    );
  }
}

class _WelcomeOrb extends StatelessWidget {
  const _WelcomeOrb({required this.progress, required this.speaking});

  static const double _slot = AppSizes.s120;
  static const double _size = AppSizes.s120 * 2.4;

  final double progress;
  final bool speaking;

  @override
  Widget build(BuildContext context) {
    final eased = AppMotion.premiumCardCurve.transform(progress);
    final scale =
        AppMotion.premiumOrbStartScale +
        (1 - AppMotion.premiumOrbStartScale) * eased;

    return SizedBox(
      height: _slot,
      child: OverflowBox(
        maxWidth: _size,
        maxHeight: _size,
        child: Opacity(
          opacity: eased,
          child: Transform.scale(
            scale: scale,
            child: AnimatedOrb(
              size: _size,
              palette: AppOrbPalette.of(ForcedThemeMode.of(context)),
              speaking: speaking,
            ),
          ),
        ),
      ),
    );
  }
}

class _Rise extends StatelessWidget {
  const _Rise({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final eased = AppMotion.premiumCardCurve.transform(progress);

    return Opacity(
      opacity: eased,
      child: Transform.translate(
        offset: Offset(0, (1 - eased) * AppMotion.premiumRise),
        child: child,
      ),
    );
  }
}

class _CardEntrance extends StatelessWidget {
  const _CardEntrance({
    required this.progress,
    required this.ambient,
    required this.child,
  });

  final double progress;
  final Animation<double> ambient;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final eased = AppMotion.premiumCardCurve.transform(progress);
    final scale =
        AppMotion.premiumCardStartScale +
        (1 - AppMotion.premiumCardStartScale) * eased;

    return AnimatedBuilder(
      animation: ambient,
      builder: (context, child) {
        final float =
            math.sin(2 * math.pi * ambient.value) * AppMotion.premiumFloat;
        final transform = Matrix4.identity()
          ..setEntry(3, 2, AppMotion.premiumCardPerspective)
          ..translateByDouble(
            0,
            (1 - eased) * AppMotion.premiumRise * 2 + float,
            0,
            1,
          )
          ..rotateY(AppMotion.premiumCardTurn * (1 - eased))
          ..scaleByDouble(scale, scale, 1, 1);

        return Opacity(
          opacity: eased.clamp(0.0, 1.0),
          child: Transform(
            alignment: Alignment.center,
            transform: transform,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
