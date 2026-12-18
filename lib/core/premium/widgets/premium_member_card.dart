import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/chips/app_status_chip.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class PremiumMemberCard extends StatelessWidget {
  const PremiumMemberCard({
    super.key,
    required this.brand,
    required this.name,
    required this.planLabel,
    required this.sinceCaption,
    required this.sinceLabel,
    required this.sheen,
  });

  static const double aspectRatio = 1.586;
  static const double _sheenWidth = 0.38;
  static const double _sheenHeight = 1.8;
  static const double _sheenAngle = 0.32;
  static const double _sheenReach = 2.6;

  final String brand;
  final String name;
  final String planLabel;
  final String sinceCaption;
  final String sinceLabel;
  final Animation<double> sheen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.xl);

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: AppShapes.decoration(
          gradient: context.gradients.shareSheen,
          borderRadius: radius,
          side: BorderSide(color: colors.borderGlow, width: AppSizes.s1),
          shadows: [
            BoxShadow(
              color: colors.primary.withValues(
                alpha: AppOpacity.buttonGlowStrong,
              ),
              offset: const Offset(0, AppSizes.s16),
              blurRadius: AppSizes.s48,
              spreadRadius: -AppSizes.s12,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl2,
                  vertical: AppSpacing.xl2,
                ),
                child: _MemberCardContent(
                  brand: brand,
                  name: name,
                  planLabel: planLabel,
                  sinceCaption: sinceCaption,
                  sinceLabel: sinceLabel,
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: sheen,
                    builder: (context, child) => Align(
                      alignment: Alignment(
                        -_sheenReach + 2 * _sheenReach * sheen.value,
                        0,
                      ),
                      child: child,
                    ),
                    child: FractionallySizedBox(
                      widthFactor: _sheenWidth,
                      heightFactor: _sheenHeight,
                      child: Transform.rotate(
                        angle: _sheenAngle,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: context.gradients.premiumSheen,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberCardContent extends StatelessWidget {
  const _MemberCardContent({
    required this.brand,
    required this.name,
    required this.planLabel,
    required this.sinceCaption,
    required this.sinceLabel,
  });

  final String brand;
  final String name;
  final String planLabel;
  final String sinceCaption;
  final String sinceLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppGlyph(AppIcons.premium, size: AppIconSizes.md),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                brand,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionSemiBold.copyWith(
                  color: colors.textPrimary,
                  letterSpacing: AppSizes.s2,
                ),
              ),
            ),
            AppStatusChip(
              label: planLabel,
              variant: AppStatusChipVariant.outlined,
              height: AppSizes.s24,
              labelStyle: AppTypography.labelSmallSemiBold,
            ),
          ],
        ),
        const Spacer(),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            name,
            maxLines: 1,
            style: AppTypography.heroTitle.copyWith(color: colors.textPrimary),
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Text(
              sinceCaption,
              style: AppTypography.captionSemiBold.copyWith(
                color: colors.textSubtle,
                letterSpacing: AppSizes.s1,
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Text(
              sinceLabel,
              style: AppTypography.captionSemiBold.copyWith(
                color: colors.primary,
                letterSpacing: AppSizes.s1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
