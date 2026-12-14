import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/effects/liquid_glass.dart';
import 'package:floww/config/widgets/headers/screen_title.dart';
import 'package:floww/config/widgets/images/cached_avatar_image.dart';
import 'package:floww/config/widgets/placeholders/app_pulse_placeholder.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/constants/app_icons.dart';

class ProfileTitleHeader extends StatelessWidget {
  const ProfileTitleHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.streakCount,
    this.avatarUrl,
    this.avatarInitial,
    this.onAvatarTap,
    this.onStreakTap,
    this.action,
    this.accessory,
    this.scaleTitleToFit = false,
  });

  final String eyebrow;
  final String title;
  final bool scaleTitleToFit;
  final int streakCount;
  final String? avatarUrl;
  final String? avatarInitial;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onStreakTap;
  final Widget? action;
  final Widget? accessory;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    final accessory = this.accessory;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ScreenTitle(
            eyebrow: eyebrow,
            title: title,
            scaleTitleToFit: scaleTitleToFit,
          ),
        ),
        SizedBox(width: AppSpacing.lg),
        if (action != null) ...[action, SizedBox(width: AppSpacing.md)],
        if (accessory != null) ...[accessory, SizedBox(width: AppSpacing.md)],
        PressScale(
          onTap: onStreakTap,
          child: _StreakBadge(count: streakCount),
        ),
        SizedBox(width: AppSpacing.md),
        PressScale(
          onTap: onAvatarTap,
          child: _UserAvatar(avatarUrl: avatarUrl, initial: avatarInitial),
        ),
      ],
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      borderRadius: BorderRadius.circular(AppRadius.full),
      blurSigma: AppGlass.blurSigmaLight,
      refraction: AppGlass.refractionSoft,
      thickness: AppGlass.edgeThicknessTight,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: SizedBox(
          height: AppSizes.s40,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppGlyph(
                AppIcons.streak,
                color: context.colors.accentOrange,
                size: AppIconSizes.md,
              ),
              SizedBox(width: AppSpacing.xs),
              Text(
                '$count',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({this.avatarUrl, this.initial});

  static const double _borderWidth = 1.5;
  static const double _borderOpacity = 0.5;
  static const double _backgroundOpacity = 0.35;

  final String? avatarUrl;
  final String? initial;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = this.avatarUrl;
    final fallback = _AvatarFallback(initial: initial);

    return Container(
      height: AppSizes.s40,
      width: AppSizes.s40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colors.backgroundPrimary.withValues(
          alpha: _backgroundOpacity,
        ),
        border: Border.all(
          color: context.colors.textPrimary.withValues(alpha: _borderOpacity),
          width: _borderWidth,
        ),
      ),
      child: ClipOval(
        child: avatarUrl == null
            ? fallback
            : CachedAvatarImage(
                url: avatarUrl,
                size: AppSizes.s40,
                placeholder: AppPulsePlaceholder(child: fallback),
                error: fallback,
              ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({this.initial});

  final String? initial;

  @override
  Widget build(BuildContext context) {
    final initial = this.initial;

    if (initial == null || initial.isEmpty) {
      return AppGlyph(
        AppIcons.profile,
        color: context.colors.textPrimary,
        size: AppIconSizes.lg,
      );
    }

    return Center(
      child: Text(
        initial,
        style: AppTypography.bodyLargeBold.copyWith(
          color: context.colors.textPrimary,
        ),
      ),
    );
  }
}
