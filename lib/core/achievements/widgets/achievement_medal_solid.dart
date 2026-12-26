import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/widgets/painters/medal_painter.dart';
import 'package:floww/core/achievements/models/achievement_unlock_frame.dart';
import 'package:floww/core/achievements/widgets/achievement_medal_art.dart';

class AchievementMedalSolid {
  AchievementMedalSolid({
    required this.art,
    required this.shine,
    required this.shade,
  });

  final AchievementMedalArt art;
  final Color shine;
  final Color shade;

  static const int _segments = 220;
  static const double _perspective = 0.0014;
  static const double _depthRatio = 0.085;
  static const double _lightX = -0.42;
  static const double _lightY = -0.68;
  static const double _lightZ = -0.6;
  static const double _ambient = 0.16;
  static const double _ridge = 0.84;
  static const double _turnedShade = 0.5;
  static const double _bandTilt = 0.42;
  static const double _glintReach = 1.7;
  static const double _glintWidth = 0.42;
  static const double _sweepWidth = 0.2;

  final Float32List _corners = Float32List(_segments * 12);
  final Int32List _colors = Int32List(_segments * 6);
  final Paint _edgePaint = Paint();
  late final Float32List _outline = _trace();

  Float32List _trace() {
    final path = MedalPainter.pathOf(
      art.shape,
      Offset.zero,
      AchievementMedalArt.bodyScale,
    );
    final metric = path.computeMetrics().first;
    final points = Float32List(_segments * 4);
    for (var i = 0; i < _segments; i++) {
      final tangent = metric.getTangentForOffset(
        metric.length * i / _segments,
      )!;
      final normal = Offset(tangent.vector.dy, -tangent.vector.dx);
      final facing =
          normal.dx * tangent.position.dx + normal.dy * tangent.position.dy;
      final outward = facing < 0 ? -normal : normal;
      points
        ..[i * 4] = tangent.position.dx
        ..[i * 4 + 1] = tangent.position.dy
        ..[i * 4 + 2] = outward.dx
        ..[i * 4 + 3] = outward.dy;
    }
    return points;
  }

  void paint(
    Canvas canvas,
    Offset center,
    double side,
    AchievementUnlockFrame frame,
  ) {
    if (frame.light <= 0) return;
    canvas
      ..save()
      ..translate(center.dx, center.dy + frame.lift)
      ..scale(frame.scale);
    _paintEdge(canvas, side, frame);
    _paintFace(canvas, side, frame);
    canvas.restore();
  }

  void _paintEdge(Canvas canvas, double side, AchievementUnlockFrame frame) {
    final cosYaw = math.cos(frame.yaw);
    final sinYaw = math.sin(frame.yaw);
    final cosPitch = math.cos(frame.pitch);
    final sinPitch = math.sin(frame.pitch);
    final radius = side / 2;
    final half = side * _depthRatio / 2;
    var corners = 0;

    void corner(int index, double z, int color) {
      final x = _outline[index * 4] * radius;
      final y = _outline[index * 4 + 1] * radius;
      final turnedZ = -x * sinYaw + z * cosYaw;
      final w = 1 + _perspective * (y * sinPitch + turnedZ * cosPitch);
      _corners[corners * 2] = (x * cosYaw + z * sinYaw) / w;
      _corners[corners * 2 + 1] = (y * cosPitch - turnedZ * sinPitch) / w;
      _colors[corners++] = color;
    }

    for (var i = 0; i < _segments; i++) {
      final next = (i + 1) % _segments;
      final normalX = _outline[i * 4 + 2];
      final normalY = _outline[i * 4 + 3];
      final turnedZ = -normalX * sinYaw;
      final nx = normalX * cosYaw;
      final ny = normalY * cosPitch - turnedZ * sinPitch;
      final nz = normalY * sinPitch + turnedZ * cosPitch;
      final level =
          _ambient + math.max(0, nx * _lightX + ny * _lightY + nz * _lightZ);
      final color = _edgeColor(
        level * (i.isEven ? 1 : _ridge) * frame.light,
      ).toARGB32();
      corner(i, -half, color);
      corner(next, -half, color);
      corner(i, half, color);
      corner(next, -half, color);
      corner(next, half, color);
      corner(i, half, color);
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      _corners,
      colors: _colors,
    );
    canvas.drawVertices(vertices, BlendMode.dst, _edgePaint);
    vertices.dispose();
  }

  Color _edgeColor(double level) {
    final [core, mid, deep] = art.metal;
    final body = Color.lerp(
      Color.lerp(shade, deep, (level * 4).clamp(0.0, 1.0)),
      mid,
      (level * 1.3).clamp(0.0, 1.0),
    );
    return Color.lerp(body, core, (level * 1.5 - 0.7).clamp(0.0, 1.0))!;
  }

  void _paintFace(Canvas canvas, double side, AchievementUnlockFrame frame) {
    final facing = math.cos(frame.yaw) * math.cos(frame.pitch);
    final showsFront = facing >= 0;
    final half = side * _depthRatio / 2;
    final pose = Matrix4.identity()
      ..setEntry(3, 2, _perspective)
      ..rotateX(frame.pitch)
      ..rotateY(frame.yaw)
      ..translateByDouble(0, 0, showsFront ? -half : half, 1);
    if (!showsFront) pose.rotateY(math.pi);

    final image = showsFront ? art.front : art.back;
    final level = (1 - _turnedShade * (1 - facing.abs())) * frame.light;
    canvas
      ..save()
      ..transform(pose.storage)
      ..drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            Color.lerp(shade, shine, level)!,
            BlendMode.modulate,
          ),
      );

    final body = MedalPainter.pathOf(
      art.shape,
      Offset.zero,
      side / 2 * AchievementMedalArt.bodyScale,
    );
    final turn = math.sin(frame.yaw) * (showsFront ? 1 : -1);
    _paintBand(
      canvas,
      body,
      side,
      -turn * _glintReach * side / 2,
      side * _glintWidth,
      AppOpacity.innerGlow * frame.light,
    );
    final sweep = frame.sweep;
    if (sweep != null) {
      _paintBand(
        canvas,
        body,
        side,
        sweep * side,
        side * _sweepWidth,
        AppOpacity.barGlow * frame.light,
      );
    }
    canvas.restore();
  }

  void _paintBand(
    Canvas canvas,
    Path body,
    double side,
    double position,
    double width,
    double alpha,
  ) {
    if (position.abs() > side) return;
    final along = Offset(math.cos(_bandTilt), math.sin(_bandTilt));
    canvas.drawPath(
      body,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.linear(
          along * (position - width),
          along * (position + width),
          [
            shine.withValues(alpha: 0),
            shine.withValues(alpha: alpha),
            shine.withValues(alpha: 0),
          ],
          const [0, 0.5, 1],
        ),
    );
  }
}
