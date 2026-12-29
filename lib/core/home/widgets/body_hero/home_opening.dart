import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';

class HomeOpening extends StatelessWidget {
  const HomeOpening({super.key, required this.children});

  static const double _glowHeight = 520;
  static const double _glowRise = 250;
  static const double _glowBleed = 120;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -AppSpacing.xl - _glowBleed,
          right: -AppSpacing.xl - _glowBleed,
          top: -_glowRise,
          height: _glowHeight,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const OvalBorder(),
                gradient: AppGradientTokens.softHalo(
                  context.colors.primary,
                  AppOpacity.accentCardBorder,
                  fit: const EllipseFit(),
                ),
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ],
    );
  }
}
