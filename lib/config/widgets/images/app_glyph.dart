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
    this.tone,
    this.monochrome = false,
    this.glow = true,
    this.alignment = Alignment.center,
  });

  final IconData? icon;
  final double? size;
  final Color? color;
  final Color? tone;
  final bool monochrome;
  final bool glow;
  final AlignmentGeometry alignment;

  static const double _inkLuminance = 0.08;
  static const double _toneGain = 1.5;
  static const double _toneLift = 0.25;
  static const double _toneChannels = 3;

  static void precache(Iterable<IconData> icons) {
    for (final icon in icons) {
      final asset = AppIcons.assetOf(icon);
      if (asset == null) continue;
      final loader = SvgAssetLoader(asset);
      svg.cache.putIfAbsent(
        loader.cacheKey(null),
        () => loader.loadBytes(null),
      );
    }
  }

  static bool _isInk(Color? color) =>
      color != null && color.computeLuminance() < _inkLuminance;

  static ColorFilter _toneFilter(Color tone) {
    List<double> row(double channel) {
      final weight = (channel * _toneGain + _toneLift) / _toneChannels;
      return [weight, weight, weight, 0, 0];
    }

    return ColorFilter.matrix([
      ...row(tone.r),
      ...row(tone.g),
      ...row(tone.b),
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final asset = AppIcons.assetOf(icon);
    final color = this.color;
    final tone = this.tone;
    if (asset == null) return Icon(icon, size: size, color: color);
    final box = size ?? IconTheme.of(context).size ?? AppIconSizes.lg;
    final dimension = box * AppIconSizes.glyphScale;
    final tint = color != null && (monochrome || _isInk(color));
    final picture = SvgPicture.asset(
      asset,
      width: dimension,
      height: dimension,
      colorFilter: tint
          ? ColorFilter.mode(color, BlendMode.srcIn)
          : (tone == null ? null : _toneFilter(tone)),
    );
    return SizedBox.square(
      dimension: box,
      child: Align(
        alignment: alignment,
        child: _decorate(picture, dimension, tint, color),
      ),
    );
  }

  Widget _decorate(Widget picture, double dimension, bool tint, Color? color) {
    if (tint) return picture;
    if (color != null && color.a < 1) {
      return Opacity(opacity: color.a, child: picture);
    }
    if (!glow || const bool.fromEnvironment('PERF_OFF_GLOW')) return picture;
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
