import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';

class AppRatingRow extends StatelessWidget {
  const AppRatingRow({
    super.key,
    required this.statement,
    required this.scale,
    required this.selected,
    required this.onSelected,
    this.labels,
    this.lowLabel,
    this.highLabel,
    this.dense = false,
  });

  final String statement;
  final List<int> scale;
  final int? selected;
  final ValueChanged<int> onSelected;
  final List<String>? labels;
  final String? lowLabel;
  final String? highLabel;
  final bool dense;

  bool get _hasAnchors => lowLabel != null || highLabel != null;

  String get _inlineAnchors =>
      [lowLabel, highLabel].whereType<String>().join(' – ');

  static const double _midpoint = 0.5;

  Color _toneOf(BuildContext context, int index) {
    final colors = context.colors;
    final last = scale.length - 1;
    final position = last <= 0 ? 1.0 : index / last;
    return position <= _midpoint
        ? Color.lerp(colors.destructive, colors.warning, position / _midpoint)!
        : Color.lerp(
            colors.warning,
            colors.success,
            (position - _midpoint) / _midpoint,
          )!;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                statement,
                style: AppTypography.bodyMediumMedium.copyWith(
                  color: context.colors.textPrimary,
                ),
              ),
            ),
            if (dense && _hasAnchors) ...[
              SizedBox(width: AppSpacing.md),
              Text(
                _inlineAnchors,
                style: AppTypography.bodySmallMedium.copyWith(
                  color: context.colors.textSubtle,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: dense ? AppSpacing.sm : AppSpacing.md),
        Row(
          children: [
            for (var i = 0; i < scale.length; i++) ...[
              if (i > 0) SizedBox(width: AppSpacing.md),
              Expanded(
                child: _RatingTile(
                  label: labels != null && i < labels!.length
                      ? labels![i]
                      : '${scale[i]}',
                  tone: _toneOf(context, i),
                  height: dense ? AppSizes.s40 : AppSizes.s44,
                  isLit: selected != null && scale[i] <= selected!,
                  isSelected: scale[i] == selected,
                  onTap: () => onSelected(scale[i]),
                ),
              ),
            ],
          ],
        ),
        if (!dense && _hasAnchors) ...[
          SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  lowLabel ?? '',
                  style: AppTypography.bodySmallMedium.copyWith(
                    color: context.colors.textSubtle,
                  ),
                ),
              ),
              Text(
                highLabel ?? '',
                style: AppTypography.bodySmallMedium.copyWith(
                  color: context.colors.textSubtle,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _RatingTile extends StatelessWidget {
  const _RatingTile({
    required this.label,
    required this.tone,
    required this.height,
    required this.isLit,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Color tone;
  final double height;
  final bool isLit;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.expand,
        curve: AppMotion.expandCurve,
        height: height,
        alignment: Alignment.center,
        decoration: AppShapes.decoration(
          color: isLit
              ? tone.withValues(alpha: AppOpacity.tintFill)
              : colors.backgroundSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: isLit ? tone : colors.borderSubtle,
            width: AppSizes.s1,
          ),
          shadows: isLit
              ? [
                  BoxShadow(
                    color: tone.withValues(
                      alpha: isSelected
                          ? AppOpacity.buttonGlowStrong
                          : AppOpacity.buttonGlow,
                    ),
                    blurRadius: isSelected ? AppSizes.s16 : AppSizes.s12,
                    spreadRadius: -AppSizes.s2,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.fade,
          softWrap: false,
          style:
              (label.length > 2
                      ? AppTypography.bodySmallSemiBold
                      : AppTypography.bodyLargeSemiBold)
                  .copyWith(color: isLit ? tone : colors.textSecondary),
        ),
      ),
    );
  }
}
