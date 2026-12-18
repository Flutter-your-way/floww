import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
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

class AnswersCatchUpCard extends StatelessWidget {
  const AnswersCatchUpCard({super.key, this.bottomGap = 0});

  static const String actionLabel = 'Answer now';

  final double bottomGap;

  static String titleOf(int count) =>
      'WAVE has $count new ${count == 1 ? 'question' : 'questions'}';

  static const String message =
      'About a minute. They set your first-week dose, targets and level, '
      'so your plan fits you better.';

  void _open(SafetyProvider safety) {
    final args = safety.answersCatchUpArgs;
    if (args == null) return;
    HapticManager.light();
    NavigationService.instance.push(
      AppRouter.editOnboardingAnswer,
      arguments: args,
    );
  }

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyProvider>();
    if (!safety.needsAnswersCatchUp || safety.isLocked) {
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
              title: titleOf(safety.missingAnswers.length),
              leading: const WaveAvatarBadge(
                size: AppSizes.s28,
                contained: true,
              ),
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
