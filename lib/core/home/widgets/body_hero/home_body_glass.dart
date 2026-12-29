import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';

class HomeBodyGlass extends StatelessWidget {
  const HomeBodyGlass({
    super.key,
    required this.height,
    required this.padding,
    required this.child,
  });

  final double height;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: padding,
      decoration: ShapeDecoration(
        gradient: AppGradientTokens.bodyPin,
        shape: StadiumBorder(
          side: BorderSide(
            color: context.colors.textPrimary.withValues(
              alpha: AppGlass.innerGlowOpacity,
            ),
            width: AppSizes.s1,
          ),
        ),
      ),
      child: Center(widthFactor: 1, child: child),
    );
  }
}
