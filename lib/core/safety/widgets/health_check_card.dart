import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/safety/providers/safety_provider.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class HealthCheckCard extends StatelessWidget {
  const HealthCheckCard({super.key, this.bottomGap = 0});

  static const String title = 'Finish your health check';
  static const String message =
      'WAVE added a short safety check: eight yes/no questions, about 20 '
      'seconds. It keeps your plan safe for you.';
  static const String actionLabel = 'Start health check';

  final double bottomGap;

  void _open(SafetyProvider safety) {
    HapticManager.light();
    NavigationService.instance.push(
      AppRouter.editOnboardingAnswer,
      arguments: safety.catchUpArgs,
    );
  }

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyProvider>();
    if (!safety.needsHealthCheck || safety.isLocked) {
      return const SizedBox.shrink();
    }
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: AppCard(
        variant: AppCardVariant.highlighted,
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardHeader(
              title: title,
              icon: AppIcons.shield,
              iconColor: colors.primary,
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              message,
              style: AppTypography.bodyMediumRegular.copyWith(
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            PillButton(
              variant: PillButtonVariant.primary,
              label: actionLabel,
              height: AppSizes.s48,
              labelStyle: AppTypography.labelLargeSemiBold,
              onPressed: () => _open(safety),
            ),
          ],
        ),
      ),
    );
  }
}
