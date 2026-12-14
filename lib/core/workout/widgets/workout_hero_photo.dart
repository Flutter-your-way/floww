import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/remote_image.dart';
import 'package:floww/config/constants/app_icons.dart';

class WorkoutHeroPhoto extends StatelessWidget {
  const WorkoutHeroPhoto({
    super.key,
    required this.imageUrl,
    this.height,
    this.fill = false,
    this.showsWhole = false,
    this.alignment = subjectFocus,
  });

  static const Alignment subjectFocus = Alignment(0, -0.6);

  final String? imageUrl;
  final double? height;
  final bool fill;
  final bool showsWhole;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final height = this.height;
    final wholeFrame = showsWhole && imageUrl != null;

    return ConstrainedBox(
      constraints: fill
          ? const BoxConstraints.expand()
          : height == null
          ? const BoxConstraints(minHeight: AppSizes.s160)
          : BoxConstraints.tightFor(width: double.infinity, height: height),
      child: Stack(
        fit: fill || wholeFrame ? StackFit.expand : StackFit.passthrough,
        children: [
          if (wholeFrame)
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              bottom: AppSpacing.xs,
              child: _WholePhoto(imageUrl: imageUrl),
            )
          else
            RemoteImage(
              url: imageUrl,
              fit: height == null && !fill ? BoxFit.fitWidth : BoxFit.cover,
              alignment: alignment,
              fallbackIcon: AppIcons.workouts,
              fallbackIconSize: AppSizes.s40,
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: wholeFrame ? AppSizes.s64 : AppSizes.s32,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: wholeFrame
                    ? context.gradients.photoFade
                    : context.gradients.bottomFade,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WholePhoto extends StatelessWidget {
  const _WholePhoto({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: AppGlass.blurSigma,
              sigmaY: AppGlass.blurSigma,
              tileMode: TileMode.clamp,
            ),
            child: RemoteImage(
              url: imageUrl,
              fit: BoxFit.cover,
              showSpinner: false,
              fallbackIcon: AppIcons.workouts,
              fallbackIconSize: AppSizes.s40,
            ),
          ),
        ),
        ColoredBox(color: context.colors.scrim),
        RemoteImage(
          url: imageUrl,
          fit: BoxFit.contain,
          fallbackIcon: AppIcons.workouts,
          fallbackIconSize: AppSizes.s40,
        ),
      ],
    );
  }
}
