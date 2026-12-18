import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';

class AppShapes {
  AppShapes._();

  static RoundedSuperellipseBorder border({
    required BorderRadiusGeometry borderRadius,
    BorderSide side = BorderSide.none,
  }) => RoundedSuperellipseBorder(borderRadius: borderRadius, side: side);

  static ShapeDecoration decoration({
    required BorderRadiusGeometry borderRadius,
    Color? color,
    Gradient? gradient,
    DecorationImage? image,
    BorderSide side = BorderSide.none,
    List<BoxShadow>? shadows,
  }) => ShapeDecoration(
    color: color,
    gradient: gradient,
    image: image,
    shadows: shadows,
    shape: border(borderRadius: borderRadius, side: side),
  );

  static List<BoxShadow> highlightGlow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: AppOpacity.buttonGlow),
      blurRadius: AppSizes.s24,
    ),
  ];

  static BorderSide highlightSide(Color color) => BorderSide(
    color: color.withValues(alpha: AppOpacity.accentCardBorder),
    width: AppSizes.s1,
  );
}
