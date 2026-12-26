import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/painters/medal_painter.dart';
import 'package:floww/core/achievements/models/achievement.dart';
import 'package:floww/core/achievements/widgets/achievement_badge.dart';

class AchievementMedalArt {
  const AchievementMedalArt({
    required this.front,
    required this.back,
    required this.shape,
    required this.metal,
  });

  final ui.Image front;
  final ui.Image back;
  final MedalShape shape;
  final List<Color> metal;

  static const double bodyScale = 0.97;

  static const double _bevel = 0.93;
  static const double _groove = 0.79;
  static const double _face = 0.74;
  static const double _hairline = 0.69;
  static const double _shieldLift = 0.04;
  static const double _soloIcon = 0.4;
  static const double _stackedIcon = 0.3;
  static const double _soloLabel = 0.3;
  static const double _stackedLabel = 0.21;

  void dispose() {
    front.dispose();
    back.dispose();
  }

  static Future<AchievementMedalArt> render({
    required Achievement achievement,
    required List<Color> metal,
    required Color face,
    required Color shine,
    required Color shade,
    required double side,
  }) async {
    final shape = AchievementBadge.shapeOf(achievement.rarity);
    final icons = await Future.wait([
      _pictureOf(achievement.icon),
      _pictureOf(AppIcons.flow),
    ]);

    Future<ui.Image> draw(PictureInfo? icon, int turns, String? label) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..translate(side / 2, side / 2);
      _paintBody(canvas, side / 2, shape, metal, face, shine, shade);
      _paintEmblem(canvas, side, shape, metal, icon, turns, label);
      final picture = recorder.endRecording();
      final image = await picture.toImage(side.ceil(), side.ceil());
      picture.dispose();
      return image;
    }

    try {
      final faces = await Future.wait([
        draw(icons.first, achievement.iconTurns, achievement.badgeLabel),
        draw(icons.last, 0, null),
      ]);
      return AchievementMedalArt(
        front: faces.first,
        back: faces.last,
        shape: shape,
        metal: metal,
      );
    } finally {
      for (final icon in icons) {
        icon?.picture.dispose();
      }
    }
  }

  static Future<PictureInfo?> _pictureOf(IconData icon) async {
    final asset = AppIcons.assetOf(icon);
    if (asset == null) return null;
    try {
      return await vg.loadPicture(SvgAssetLoader(asset), null);
    } catch (error) {
      debugPrint('medal icon unavailable: $error');
      return null;
    }
  }

  static Paint _sheenStroke(Rect bounds, List<Color> colors, double width) =>
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(bounds);

  static void _paintBody(
    Canvas canvas,
    double radius,
    MedalShape shape,
    List<Color> metal,
    Color face,
    Color shine,
    Color shade,
  ) {
    final [core, mid, deep] = metal;
    final bounds = Rect.fromCircle(center: Offset.zero, radius: radius);
    Path at(double scale) =>
        MedalPainter.pathOf(shape, Offset.zero, radius * scale);
    final dark = Color.lerp(deep, face, 0.7)!;
    final body = at(bodyScale);

    canvas
      ..drawPath(
        body,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: metal,
          ).createShader(bounds),
      )
      ..drawPath(
        body,
        Paint()
          ..blendMode = BlendMode.softLight
          ..shader = SweepGradient(
            colors: [
              for (var i = 0; i <= 4; i++)
                i.isEven
                    ? shine
                    : shade.withValues(alpha: AppOpacity.mutedIcon),
            ],
            transform: const GradientRotation(-math.pi / 3),
          ).createShader(bounds),
      )
      ..drawPath(
        at(_bevel),
        _sheenStroke(bounds, [shine, mid, deep, core], radius * 0.022),
      )
      ..drawPath(
        at(bodyScale - 0.008),
        _sheenStroke(bounds, [core, mid, deep], radius * 0.016),
      );

    final well = at(_face);
    canvas
      ..drawPath(
        at(_groove),
        _sheenStroke(bounds, [dark, deep, core], radius * 0.05),
      )
      ..drawPath(
        well,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, -0.25),
            radius: 0.72,
            colors: [
              Color.lerp(face, mid, 0.34)!,
              Color.lerp(face, deep, 0.24)!,
              Color.lerp(face, shade, 0.6)!,
            ],
            stops: const [0, 0.5, 1],
          ).createShader(bounds),
      )
      ..save()
      ..clipPath(well)
      ..drawPath(
        well,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.12
          ..color = shade.withValues(alpha: AppOpacity.iconGlow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.05),
      )
      ..restore()
      ..drawPath(
        at(_hairline),
        _sheenStroke(bounds, [
          mid.withValues(alpha: AppOpacity.softGlow),
          core.withValues(alpha: AppOpacity.fadedIcon),
        ], radius * 0.01),
      );
  }

  static void _paintEmblem(
    Canvas canvas,
    double side,
    MedalShape shape,
    List<Color> metal,
    PictureInfo? icon,
    int turns,
    String? label,
  ) {
    final isStacked = icon != null && label != null;
    final iconSide = side * (isStacked ? _stackedIcon : _soloIcon);
    final text =
        label == null
              ? null
              : TextPainter(
                  textDirection: TextDirection.ltr,
                  text: TextSpan(
                    text: label,
                    style: AppTypography.bodySmallExtraBold.copyWith(
                      fontSize: side * (isStacked ? _stackedLabel : _soloLabel),
                      height: 1,
                      foreground: Paint()
                        ..shader = LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [metal[0], metal[1]],
                        ).createShader(Rect.fromLTWH(0, 0, side, side * 0.22)),
                    ),
                  ),
                )
          ?..layout();

    final height =
        (icon == null ? 0.0 : iconSide * AppIconSizes.glyphScale) +
        (text?.height ?? 0) +
        (isStacked ? side * 0.015 : 0);
    var top =
        -height / 2 - (shape == MedalShape.shield ? side * _shieldLift : 0);

    if (icon != null) {
      final extent = iconSide * AppIconSizes.glyphScale;
      final center = Offset(0, top + extent / 2);
      void drawIcon() => canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(turns * math.pi / 2)
        ..scale(extent / icon.size.width, extent / icon.size.height)
        ..translate(-icon.size.width / 2, -icon.size.height / 2)
        ..drawPicture(icon.picture)
        ..restore();
      canvas.saveLayer(
        null,
        Paint()
          ..color = metal[0].withValues(alpha: AppOpacity.iconGlow)
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: extent * 0.16,
            sigmaY: extent * 0.16,
          ),
      );
      drawIcon();
      canvas.restore();
      drawIcon();
      top += extent + (isStacked ? side * 0.015 : 0);
    }
    if (text != null) {
      text
        ..paint(canvas, Offset(-text.width / 2, top))
        ..dispose();
    }
  }
}
