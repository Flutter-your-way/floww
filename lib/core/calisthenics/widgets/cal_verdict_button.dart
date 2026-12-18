import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

enum CalVerdict { pass, notYet }

class CalVerdictButton extends StatelessWidget {
  const CalVerdictButton({
    super.key,
    required this.verdict,
    required this.selected,
    required this.onTap,
  });

  final CalVerdict verdict;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isPass = verdict == CalVerdict.pass;
    final accent = isPass ? colors.success : colors.destructiveBorder;
    final foreground = selected ? accent : colors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: AppMotion.expand,
          curve: Curves.easeOut,
          height: AppSizes.s48,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: AppShapes.decoration(
            color: selected
                ? accent.withValues(alpha: AppOpacity.accentCardFill)
                : colors.textPrimary.withValues(
                    alpha: AppOpacity.accentCardFillQuiet,
                  ),
            borderRadius: BorderRadius.circular(AppRadius.full),
            side: BorderSide(
              color: selected
                  ? accent.withValues(alpha: AppOpacity.accentCardBorder)
                  : colors.borderSubtle,
            ),
            shadows: [
              BoxShadow(
                color: selected
                    ? accent.withValues(alpha: AppOpacity.softGlow)
                    : Colors.transparent,
                offset: const Offset(0, AppSizes.s4),
                blurRadius: AppSizes.s16,
                spreadRadius: -AppSizes.s4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppGlyph(
                isPass ? AppIcons.check : AppIcons.close,
                size: AppIconSizes.sm,
              ),
              SizedBox(width: AppSpacing.sm),
              Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: AppMotion.expand,
                  curve: Curves.easeOut,
                  style: AppTypography.labelLargeSemiBold.copyWith(
                    color: foreground,
                  ),
                  child: Text(
                    isPass ? 'Pass' : 'Not yet',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
