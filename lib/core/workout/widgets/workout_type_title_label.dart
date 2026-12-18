import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WorkoutTypeTitleLabel extends StatelessWidget {
  const WorkoutTypeTitleLabel({
    super.key,
    required this.title,
    this.openProgress = kAlwaysDismissedAnimation,
  });

  final String title;
  final Animation<double> openProgress;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.textPrimary;

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSize(
          duration: AppMotion.expand,
          curve: AppMotion.expandGentleCurve,
          alignment: AlignmentDirectional.centerStart,
          clipBehavior: Clip.none,
          child: AnimatedSwitcher(
            duration: AppMotion.expand,
            switchInCurve: AppMotion.expandCurve,
            switchOutCurve: AppMotion.collapseCurve,
            layoutBuilder: (current, previous) => Stack(
              clipBehavior: Clip.none,
              alignment: AlignmentDirectional.centerStart,
              children: [
                for (final child in previous)
                  PositionedDirectional(start: 0, top: 0, child: child),
                ?current,
              ],
            ),
            child: Text(
              title,
              key: ValueKey(title),
              maxLines: 1,
              style: AppTypography.heading3ExtraBoldItalic.copyWith(
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        AnimatedBuilder(
          animation: openProgress,
          builder: (context, child) {
            final accent = context.colors.primary;
            final open = openProgress.value;
            return Container(
              width: AppSizes.s28,
              height: AppSizes.s28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: AppOpacity.chevronDisc * open),
              ),
              child: Transform.rotate(
                angle:
                    AppMotion.typeMenuChevronCurve.transform(open) *
                    AppMotion.halfTurn *
                    2 *
                    math.pi,
                child: AppGlyph(
                  AppIcons.chevronDown,
                  size: AppIconSizes.sm,
                  color: Color.lerp(color, accent, open),
                  monochrome: true,
                ),
              ),
            );
          },
        ),
      ],
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.s44),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: row,
        ),
      ),
    );
  }
}
