import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_body_side.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';

@immutable
class AnatomyFrame {
  const AnatomyFrame({
    required this.x,
    required this.y,
    required this.z,
    required this.halfWidth,
    required this.halfHeight,
  }) : _from = null,
       _to = null,
       _t = 0;

  const AnatomyFrame._between(
    AnatomyFrame from,
    AnatomyFrame to,
    double t, {
    required this.x,
    required this.y,
    required this.z,
    required this.halfWidth,
    required this.halfHeight,
  }) : _from = from,
       _to = to,
       _t = t;

  factory AnatomyFrame.body(AnatomyMesh mesh) => AnatomyFrame(
    x: 0,
    y: mesh.centerY,
    z: 0,
    halfWidth: mesh.radius * _bodyMargin,
    halfHeight: mesh.height / 2 * _bodyMargin,
  );

  factory AnatomyFrame.region(
    AnatomyRegion region, {
    double margin = _focusMargin,
  }) => AnatomyFrame(
    x: region.center.x,
    y: region.center.y,
    z: region.center.z,
    halfWidth: region.radius * margin,
    halfHeight: region.radius * margin,
  );

  factory AnatomyFrame.closeUp(AnatomyMesh mesh, AnatomyRegion region) {
    final frame = AnatomyFrame.region(region, margin: closeUpMargin);
    return AnatomyFrame(
      x: frame.x,
      y: frame.y,
      z: frame.z,
      halfWidth: math.min(frame.halfWidth, AnatomyFrame.body(mesh).halfWidth),
      halfHeight: frame.halfHeight,
    );
  }

  static const double _bodyMargin = 1.05;
  static const double _focusMargin = 1.3;
  static const double closeUpMargin = 1.75;

  final double x;
  final double y;
  final double z;
  final double halfWidth;
  final double halfHeight;
  final AnatomyFrame? _from;
  final AnatomyFrame? _to;
  final double _t;

  double fitIn(Size size) {
    final from = _from;
    final to = _to;
    if (from == null || to == null) {
      return math.min(size.height / 2 / halfHeight, size.width / 2 / halfWidth);
    }
    final start = from.fitIn(size);
    return start * math.pow(to.fitIn(size) / start, _t);
  }

  AnatomyFrame lerp(AnatomyFrame to, double t) {
    if (t <= 0) return this;
    if (t >= 1) return to;
    return AnatomyFrame._between(
      this,
      to,
      t,
      x: lerpDouble(x, to.x, t)!,
      y: lerpDouble(y, to.y, t)!,
      z: lerpDouble(z, to.z, t)!,
      halfWidth: lerpDouble(halfWidth, to.halfWidth, t)!,
      halfHeight: lerpDouble(halfHeight, to.halfHeight, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AnatomyFrame &&
      other.x == x &&
      other.y == y &&
      other.z == z &&
      other.halfWidth == halfWidth &&
      other.halfHeight == halfHeight &&
      other._from == _from &&
      other._to == _to &&
      other._t == _t;

  @override
  int get hashCode =>
      Object.hash(x, y, z, halfWidth, halfHeight, _from, _to, _t);
}

@immutable
class AnatomyCamera {
  const AnatomyCamera({
    this.yaw = 0,
    this.pitch = 0,
    this.zoom = 1,
    this.pan = Offset.zero,
    this.focus,
    this.frame,
  });

  final double yaw;
  final double pitch;
  final double zoom;
  final Offset pan;
  final MuscleGroup? focus;
  final AnatomyFrame? frame;

  static double yawOf(MuscleBodySide side) => switch (side) {
    MuscleBodySide.front => 0,
    MuscleBodySide.back => math.pi,
  };

  static MuscleBodySide sideOf(double yaw) =>
      math.cos(yaw) >= 0 ? MuscleBodySide.front : MuscleBodySide.back;

  @override
  bool operator ==(Object other) =>
      other is AnatomyCamera &&
      other.yaw == yaw &&
      other.pitch == pitch &&
      other.zoom == zoom &&
      other.pan == pan &&
      other.focus == focus &&
      other.frame == frame;

  @override
  int get hashCode => Object.hash(yaw, pitch, zoom, pan, focus, frame);
}

class AnatomyProjection {
  factory AnatomyProjection(AnatomyMesh mesh, AnatomyCamera camera, Size size) {
    final region = mesh.regions[camera.focus];
    final frame =
        camera.frame ??
        (region == null
            ? AnatomyFrame.body(mesh)
            : AnatomyFrame.region(region));
    final fit = frame.fitIn(size);
    return AnatomyProjection._(
      targetX: frame.x,
      targetY: frame.y,
      targetZ: frame.z,
      scale: fit * camera.zoom,
      distance: frame.halfHeight * _distanceFactor,
      originX: size.width / 2 + camera.pan.dx,
      originY: size.height / 2 + camera.pan.dy,
      cosYaw: math.cos(camera.yaw),
      sinYaw: math.sin(camera.yaw),
      cosPitch: math.cos(camera.pitch + _elevation),
      sinPitch: math.sin(camera.pitch + _elevation),
    );
  }

  const AnatomyProjection._({
    required this.targetX,
    required this.targetY,
    required this.targetZ,
    required this.scale,
    required this.distance,
    required this.originX,
    required this.originY,
    required this.cosYaw,
    required this.sinYaw,
    required this.cosPitch,
    required this.sinPitch,
  });

  static const double _distanceFactor = 5.5;
  static const double _elevation = 0.12;

  final double targetX;
  final double targetY;
  final double targetZ;
  final double scale;
  final double distance;
  final double originX;
  final double originY;
  final double cosYaw;
  final double sinYaw;
  final double cosPitch;
  final double sinPitch;

  Offset project(AnatomyPoint point) {
    final x0 = point.x - targetX;
    final y0 = point.y - targetY;
    final z0 = point.z - targetZ;
    final x1 = cosYaw * x0 + sinYaw * z0;
    final z1 = -sinYaw * x0 + cosYaw * z0;
    final y2 = cosPitch * y0 - sinPitch * z1;
    final z2 = sinPitch * y0 + cosPitch * z1;
    final perspective = distance / (distance - z2) * scale;
    return Offset(originX + x1 * perspective, originY - y2 * perspective);
  }

  bool faces(AnatomyPoint normal) {
    final z1 = -sinYaw * normal.x + cosYaw * normal.z;
    return sinPitch * normal.y + cosPitch * z1 > 0;
  }

  Offset anchorOf(AnatomyRegion region) => project(_surfaceOf(region));

  List<Offset> anchorsOf(AnatomyRegion region) {
    final halves = cosYaw >= 0 ? region.frontHalves : region.backHalves;
    if (halves.isEmpty) return [anchorOf(region)];
    return [for (final point in halves) project(point)];
  }

  AnatomyPoint _surfaceOf(AnatomyRegion region) {
    final facingFront = cosYaw >= 0;
    return (facingFront
            ? region.front ?? region.back
            : region.back ?? region.front) ??
        region.center;
  }
}
