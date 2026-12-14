import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/widgets/animations/tab_reveal_scope.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';

class MacroSegmentBar extends StatelessWidget {
  const MacroSegmentBar({super.key, this.hasData = true, this.fractions});

  final bool hasData;
  final List<double>? fractions;

  @override
  Widget build(BuildContext context) {
    final gradients = context.gradients;
    final fills = [
      gradients.proteinFill,
      gradients.carbsFill,
      gradients.fatsFill,
    ];

    return Container(
      height: AppSizes.s12,
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: AppShapes.decoration(
        color: context.colors.glassSurface,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: TweenAnimationBuilder<double>(
        key: ValueKey((
          TabRevealScope.epochOf(context),
          hasData,
          Object.hashAll(fractions ?? const []),
        )),
        tween: Tween<double>(begin: 0, end: 1),
        duration: AppMotion.medium,
        builder: (context, t, child) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < fills.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: _MacroSegment(
                  gradient: hasData ? fills[i] : null,
                  fill: _segmentFill(t, i) * _targetOf(i),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  double _targetOf(int index) {
    final fractions = this.fractions;
    if (fractions == null || index >= fractions.length) return 1;
    return fractions[index].clamp(0.0, 1.0);
  }

  double _segmentFill(double t, int index) {
    final start = index * AppMotion.segmentFillStep;
    final end = (start + AppMotion.segmentFillSpan).clamp(0.0, 1.0);
    return AppMotion.expandCurve.transform(Interval(start, end).transform(t));
  }
}

class _MacroSegment extends StatelessWidget {
  const _MacroSegment({required this.gradient, required this.fill});

  final LinearGradient? gradient;
  final double fill;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.full);
    final gradient = this.gradient;

    return DecoratedBox(
      decoration: AppShapes.decoration(
        color: context.colors.backgroundSurface,
        borderRadius: radius,
      ),
      child: gradient == null
          ? null
          : Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fill,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: AppShapes.decoration(
                    gradient: gradient,
                    borderRadius: radius,
                    shadows: fill > 0
                        ? AppProgressBar.glowOf(
                            gradient.colors.last,
                            AppSizes.s8,
                          )
                        : null,
                  ),
                ),
              ),
            ),
    );
  }
}
