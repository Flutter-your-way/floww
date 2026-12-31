import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/entities/exercise_video_entity.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/images/exercise_video_surface.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class ExerciseMediaFrame extends StatelessWidget {
  const ExerciseMediaFrame({
    super.key,
    required this.imageUrl,
    required this.fallbackIcon,
    this.video,
    this.isLoading = false,
  });

  static const double _landscapeAspectRatio = 16 / 9;
  static const double _portraitAspectRatio = 3 / 4;

  final String? imageUrl;
  final IconData fallbackIcon;
  final ExerciseVideo? video;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isPortrait = video?.isPortrait ?? false;
    final lock = video?.lock;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: TweenAnimationBuilder<double>(
        tween: Tween(
          end: isPortrait ? _portraitAspectRatio : _landscapeAspectRatio,
        ),
        duration: AppMotion.expand,
        curve: AppMotion.expandCurve,
        builder: (context, aspectRatio, child) =>
            AspectRatio(aspectRatio: aspectRatio, child: child),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExerciseVideoSurface(
              imageUrl: imageUrl,
              video: video,
              isLoading: isLoading,
              fallbackIcon: fallbackIcon,
              fallbackIconSize: AppSizes.s40,
              showsLockBadge: false,
            ),
            if (lock != null) _LockedVideoPrompt(lock: lock),
          ],
        ),
      ),
    );
  }
}

class _LockedVideoPrompt extends StatelessWidget {
  const _LockedVideoPrompt({required this.lock});

  static const String _planTitle = 'Watch the demo with Premium';
  static const String _limitTitle = "You've watched today's videos";
  static const String _limitMessage = 'Demos unlock again tomorrow.';
  static const String _ctaLabel = 'Upgrade';

  final ExerciseVideoLock lock;

  Future<void> _upgrade() async {
    HapticManager.medium();
    await NavigationService.instance.push(AppRouter.premiumUpgrade);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isPlan = lock == ExerciseVideoLock.plan;

    return ColoredBox(
      color: colors.scrim,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ExerciseVideoLockBadge(size: AppSizes.s44),
                SizedBox(height: AppSpacing.md),
                Text(
                  isPlan ? _planTitle : _limitTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmallSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                if (isPlan) ...[
                  SizedBox(height: AppSpacing.lg),
                  PillButton(
                    variant: PillButtonVariant.primary,
                    icon: AppIcons.premium,
                    label: _ctaLabel,
                    large: false,
                    height: AppSizes.s36,
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    onPressed: _upgrade,
                  ),
                ] else ...[
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    _limitMessage,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
