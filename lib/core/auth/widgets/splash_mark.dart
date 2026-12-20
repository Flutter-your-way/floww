import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';

class SplashMark {
  SplashMark._();

  static const Rect bounds = Rect.fromLTRB(5.9926, 5.5708, 22.0094, 22.4273);
  static const Offset _zoomAnchor = Offset(11.1, 15.3);
  static const double _zoomAnchorRadius = 1.9;

  static final Path topBlade = Path()
    ..moveTo(22.0094, 5.5708)
    ..lineTo(19.5902, 9.0261)
    ..lineTo(13.0971, 9.0261)
    ..lineTo(10.7851, 12.3289)
    ..lineTo(5.9926, 12.3289)
    ..lineTo(9.5822, 7.2021)
    ..cubicTo(10.298, 6.1798, 11.4683, 5.5708, 12.7153, 5.5708)
    ..close();

  static final Path bottomBlade = Path()
    ..moveTo(19.5892, 12.328)
    ..lineTo(17.171, 15.7833)
    ..lineTo(13.1593, 15.7833)
    ..lineTo(8.5056, 22.4273)
    ..lineTo(6.0089, 19.1494)
    ..lineTo(9.6415, 13.9593)
    ..cubicTo(10.3573, 12.937, 11.5277, 12.328, 12.7756, 12.328)
    ..close();

  static final Path path = Path()
    ..addPath(topBlade, Offset.zero)
    ..addPath(bottomBlade, Offset.zero);

  static const double _glowPadding = AppSizes.s120;

  static ui.Image renderGlow(Color color) {
    final unit = unitScale(AppSizes.s96);
    final mark = sizeFor(AppSizes.s96);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..translate(_glowPadding, _glowPadding)
      ..scale(unit)
      ..translate(-bounds.left, -bounds.top);
    for (final sigma in const [AppSizes.s12, AppSizes.s40]) {
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: AppMotion.splashGlowOpacity)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma / unit),
      );
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (mark.width + _glowPadding * 2).ceil(),
      (mark.height + _glowPadding * 2).ceil(),
    );
    picture.dispose();
    return image;
  }

  static void paintGlow(Canvas canvas, ui.Image glow, double opacity) {
    if (opacity <= 0) return;
    final unit = unitScale(AppSizes.s96);
    canvas.drawImageRect(
      glow,
      Offset.zero & Size(glow.width.toDouble(), glow.height.toDouble()),
      (bounds.topLeft - const Offset(_glowPadding, _glowPadding) / unit) &
          Size(glow.width / unit, glow.height / unit),
      Paint()
        ..filterQuality = FilterQuality.low
        ..color = Color.fromRGBO(0, 0, 0, opacity),
    );
  }

  static Size sizeFor(double height) =>
      Size(height * bounds.width / bounds.height, height);

  static double unitScale(double height) => height / bounds.height;

  static Offset _anchorIn(Size screen, double height) =>
      screen.center(Offset.zero) +
      (_zoomAnchor - bounds.center) * unitScale(height);

  static double zoomToCover(Size screen, double height) {
    final anchor = _anchorIn(screen, height);
    final reach = Offset(
      anchor.dx > screen.width / 2 ? anchor.dx : screen.width - anchor.dx,
      anchor.dy > screen.height / 2 ? anchor.dy : screen.height - anchor.dy,
    ).distance;
    return reach / (_zoomAnchorRadius * unitScale(height));
  }

  static double zoomScale(double height, double zoom) =>
      unitScale(height) * zoom;

  static Matrix4 zoomMatrix(Size screen, double height, double zoom) {
    final anchor = _anchorIn(screen, height);
    final scale = zoomScale(height, zoom);
    return Matrix4.identity()
      ..translateByDouble(anchor.dx, anchor.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-_zoomAnchor.dx, -_zoomAnchor.dy, 0, 1);
  }
}
