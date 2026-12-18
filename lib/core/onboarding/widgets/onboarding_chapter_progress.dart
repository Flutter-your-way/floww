import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';

class OnboardingChapterProgress extends StatelessWidget {
  const OnboardingChapterProgress({
    super.key,
    required this.chapterCount,
    required this.chapter,
    required this.progress,
  });

  final int chapterCount;
  final int chapter;
  final double progress;

  double _fillOf(int index) {
    if (index < chapter) return 1;
    if (index > chapter) return 0;
    return progress;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.xs,
      children: [
        for (var index = 0; index < chapterCount; index++)
          Expanded(
            child: AppProgressBar(
              progress: _fillOf(index),
              height: AppSizes.s4,
              glow: index == chapter,
              gradient: index < chapter
                  ? context.gradients.progressSettledFill
                  : null,
              trackColor: context.colors.backgroundSurface,
            ),
          ),
      ],
    );
  }
}
