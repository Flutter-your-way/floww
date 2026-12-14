import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';

class AppGlyph extends StatelessWidget {
  const AppGlyph(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.monochrome = false,
    this.glow = true,
  });

  final IconData? icon;
  final double? size;
  final Color? color;
  final bool monochrome;
  final bool glow;

  static const double _inkLuminance = 0.08;

  static bool _isInk(Color? color) =>
      color != null && color.computeLuminance() < _inkLuminance;

  @override
  Widget build(BuildContext context) {
    final asset = AppIcons.assetOf(icon);
    final color = this.color;
    if (asset == null) return Icon(icon, size: size, color: color);
    final dimension = size ?? IconTheme.of(context).size ?? AppIconSizes.lg;
    final tint = color != null && (monochrome || _isInk(color));
    final picture = SvgPicture.asset(
      asset,
      width: dimension,
      height: dimension,
      colorFilter: tint ? ColorFilter.mode(color, BlendMode.srcIn) : null,
    );
    if (tint) return picture;
    if (color != null && color.a < 1) {
      return Opacity(opacity: color.a, child: picture);
    }
    if (!glow) return picture;
    return _GlyphGlow(size: dimension, child: picture);
  }
}

class _GlyphGlow extends StatelessWidget {
  const _GlyphGlow({required this.size, required this.child});

  final double size;
  final Widget child;

  static const List<double> _fade = [
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    0,
    AppOpacity.iconGlow,
    0,
  ];

  @override
  Widget build(BuildContext context) {
    final sigma = size * AppGlass.iconGlowSpread;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        ExcludeSemantics(
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.compose(
              outer: const ColorFilter.matrix(_fade),
              inner: ui.ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: TileMode.decal,
              ),
            ),
            child: child,
          ),
        ),
        child,
      ],
    );
  }
}
