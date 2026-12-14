import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_orb_palette.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/effects/animated_orb.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';

class OnboardingAgeStopScreen extends StatelessWidget {
  const OnboardingAgeStopScreen({
    super.key,
    required this.onWrongDate,
    required this.onClose,
    this.isClosing = false,
    this.error,
  });

  static const String title = 'FLOWW is for adults for now';
  static const String message =
      "We'd love to have you at 18. Nothing you entered has been saved.";
  static const String wrongDateLabel = 'I entered the wrong date';
  static const String closeLabel = 'Close';

  static const double _orbBoxSize = AppSizes.s160;
  static const double _orbSize = AppSizes.s100 * 2;

  final VoidCallback onWrongDate;
  final VoidCallback onClose;
  final bool isClosing;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final error = this.error;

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
              CustomHeader(onBackPressed: isClosing ? null : onWrongDate),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: AppSpacing.xl4),
                      SizedBox.square(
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
                      SizedBox(height: AppSpacing.xl3),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: context.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMediumMedium.copyWith(
                          color: colors.textSubtle,
                        ),
                      ),
                      if (error != null) ...[
                        SizedBox(height: AppSpacing.lg),
                        Text(
                          error,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMediumMedium.copyWith(
                            color: colors.destructive,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              PillButton(
                variant: PillButtonVariant.outline,
                label: wrongDateLabel,
                icon: AppIcons.calendar,
                height: AppSizes.s56,
                labelStyle: AppTypography.labelLargeSemiBold,
                onPressed: isClosing ? null : onWrongDate,
              ),
              SizedBox(height: AppSpacing.lg),
              PillButton(
                variant: PillButtonVariant.primary,
                label: closeLabel,
                height: AppSizes.s56,
                labelStyle: AppTypography.labelLargeSemiBold,
                isLoading: isClosing,
                onPressed: isClosing ? null : onClose,
              ),
              SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
