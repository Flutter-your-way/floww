import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_outlined_button.dart';
import 'package:floww/core/onboarding/models/onboarding_notice.dart';

class OnboardingNoticePanel extends StatelessWidget {
  const OnboardingNoticePanel({
    super.key,
    required this.notice,
    required this.onAction,
    required this.onSecond,
  });

  final OnboardingNotice notice;
  final VoidCallback onAction;
  final VoidCallback onSecond;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final secondLabel = notice.secondLabel;

    return ColoredBox(
      color: colors.onboardingBackdrop,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xl3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: _NoticeText(notice: notice),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl3),
              CustomButton(text: notice.actionLabel, onPressed: onAction),
              if (secondLabel != null) ...[
                const SizedBox(height: AppSpacing.lg),
                CustomOutlinedButton(text: secondLabel, onPressed: onSecond),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NoticeText extends StatelessWidget {
  const _NoticeText({required this.notice});

  final OnboardingNotice notice;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          notice.title,
          textAlign: TextAlign.center,
          style: context.textTheme.displaySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          notice.message,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
