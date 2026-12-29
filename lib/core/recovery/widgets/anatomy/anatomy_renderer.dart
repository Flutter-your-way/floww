import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_camera.dart';

@immutable
class AnatomyShading {
  const AnatomyShading({
    required this.palette,
    required this.glass,
    required this.rim,
    this.selected,
    this.glow = false,
  });

  final Map<MuscleGroup, Color> palette;
  final Color glass;
  final Color rim;
  final MuscleGroup? selected;
  final bool glow;

  @override
  bool operator ==(Object other) =>
      other is AnatomyShading &&
      mapEquals(other.palette, palette) &&
      other.glass == glass &&
      other.rim == rim &&
      other.selected == selected &&
      other.glow == glow;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(
      palette.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
    glass,
    rim,
    selected,
    glow,
  );
}

@immutable
class AnatomyFloorRing {
  const AnatomyFloorRing({
    required this.size,
    required this.inset,
    required this.stroke,
    required this.color,
  });

  final Size size;
  final double inset;
  final double stroke;
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is AnatomyFloorRing &&
      other.size == size &&
      other.inset == inset &&
      other.stroke == stroke &&
      other.color == color;

  @override
  int get hashCode => Object.hash(size, inset, stroke, color);
}

@immutable
class AnatomyHit {
  const AnatomyHit({
    required this.group,
    required this.point,
    required this.normal,
  });

  final MuscleGroup group;
  final AnatomyPoint point;
  final AnatomyPoint normal;
}

class _Hit {
  const _Hit(this.a, this.b, this.c, this.wa, this.wb, this.wc);

  final int a;
  final int b;
  final int c;
  final double wa;
  final double wb;
  final double wc;

  int get dominant => wa >= wb && wa >= wc ? a : (wb >= wc ? b : c);

  AnatomyPoint blend(Float32List values) => AnatomyPoint(
    wa * values[a * 3] + wb * values[b * 3] + wc * values[c * 3],
    wa * values[a * 3 + 1] + wb * values[b * 3 + 1] + wc * values[c * 3 + 1],
    wa * values[a * 3 + 2] + wb * values[b * 3 + 2] + wc * values[c * 3 + 2],
  );
}

class AnatomySilhouette {
  static const int _bands = 96;

  final Float32List _left = Float32List(_bands);
  final Float32List _right = Float32List(_bands);
  double _height = 0;

  void _reset(double height) {
    _height = height;
    _left.fillRange(0, _bands, double.infinity);
    _right.fillRange(0, _bands, double.negativeInfinity);
  }

  void _add(double x, double y) {
    final band = (y / _height * _bands).floor();
    if (band < 0 || band >= _bands) return;
    if (x < _left[band]) _left[band] = x;
    if (x > _right[band]) _right[band] = x;
  }

  double? reach(double top, double bottom, {required bool right}) {
    if (_height <= 0) return null;
    final first = math.max(0, (top / _height * _bands).floor());
    final last = math.min(_bands - 1, (bottom / _height * _bands).floor());
    double? edge;
    for (var band = first; band <= last; band++) {
      final value = right ? _right[band] : _left[band];
      if (!value.isFinite) continue;
      if (edge == null || (right ? value > edge : value < edge)) edge = value;
    }
    return edge;
  }
}

class AnatomyRenderer {
  factory AnatomyRenderer.of(AnatomyMesh mesh) =>
      _shared[mesh] ??= AnatomyRenderer._(mesh);

  AnatomyRenderer._(this.mesh)
    : _screen = Float32List(mesh.vertexCount * 2),
      _depth = Float32List(mesh.vertexCount),
      _facing = Float32List(mesh.vertexCount),
      _colors = Int32List(mesh.vertexCount),
      _glowColors = Int32List(mesh.vertexCount),
      _sorted = Uint16List(mesh.indices.length),
      _triangleDepth = Float32List(mesh.indices.length ~/ 3),
      _triangleBucket = Uint16List(mesh.indices.length ~/ 3),
      _bucketStart = Int32List(_buckets + 1),
      _crease = _creaseOf(mesh.cavity);

  static final Expando<AnatomyRenderer> _shared = Expando();
  static const int _buckets = 2048;
  static const double _lightX = -0.55;
  static const double _lightY = 0.6;
  static const double _lightZ = 0.58;
  static const double _halfX = -0.3;
  static const double _halfY = 0.33;
  static const double _halfZ = 0.89;
  static const double _glassShine = 0.16;
  static const double _muscleShine = 0.32;
  static const double _glassFront = 0.15;
  static const double _glassRim = 0.8;
  static const double _glassLight = 0.16;
  static const double _glassCrease = 0.5;
  static const double _glassBack = 0.04;
  static const double _glassBackRim = 0.3;
  static const double _glassBackCrease = 0.14;
  static const double _glassShade = 0.45;
  static const double _muscleShade = 0.26;
  static const double _muscleRim = 0.4;
  static const double _muscleCrease = 0.35;
  static const double _muscleFront = 0.86;
  static const double _muscleBack = 0.22;
  static const double _fiber = 0.42;
  static const double _nearFacing = 0.2;
  static const double _nearReach = 2.5;
  static const double _touchSlop = 14;
  static const double _buried = 3;
  static const double _pulseGain = 0.12;
  static const double _restGlow = 0.12;
  static const double _focusGlow = 0.24;
  static const double _focusLift = 0.05;
  static const double _glowSigma = 1.6;
  static const double _feetShare = 0.16;
  static const double _channel = 255;
  static const int _channels = 4;

  final AnatomyMesh mesh;
  final Float32List _screen;
  final Float32List _depth;
  final Float32List _facing;
  final Int32List _colors;
  final Int32List _glowColors;
  final Uint16List _sorted;
  final Float32List _triangleDepth;
  final Uint16List _triangleBucket;
  final Int32List _bucketStart;
  final Float32List _crease;
  late final Uint16List _feetIndices = _feetOf(mesh);
  final Paint _body = Paint();
  final Paint _cutout = Paint()..blendMode = BlendMode.dstOut;
  final Paint _additive = Paint()..blendMode = BlendMode.plus;

  static Float32List _creaseOf(Float32List cavity) {
    final crease = Float32List(cavity.length);
    for (var v = 0; v < cavity.length; v++) {
      final fold = math.max(0.0, cavity[v]);
      crease[v] = fold * math.sqrt(fold);
    }
    return crease;
  }

  void paint(
    Canvas canvas,
    Size size,
    AnatomyCamera camera,
    AnatomyShading shading, {
    double pulse = 0,
    double focus = 1,
    double reveal = 1,
    AnatomyFloorRing? floorRing,
  }) {
    if (size.isEmpty) return;
    final projection = AnatomyProjection(mesh, camera, size);
    _shade(projection, shading, pulse, focus, reveal);
    _sortByDepth();
    if (floorRing != null) _paintFloorRing(canvas, size, floorRing, reveal);

    final body = Vertices.raw(
      VertexMode.triangles,
      _screen,
      colors: _colors,
      indices: _sorted,
    );
    canvas.drawVertices(body, BlendMode.dst, _body);
    body.dispose();
    if (!shading.glow) return;

    final sigma = projection.scale * _glowSigma;
    canvas.saveLayer(
      Offset.zero & size,
      Paint()
        ..blendMode = BlendMode.plus
        ..imageFilter = ImageFilter.blur(
          sigmaX: sigma,
          sigmaY: sigma,
          tileMode: TileMode.decal,
        ),
    );
    final glow = Vertices.raw(
      VertexMode.triangles,
      _screen,
      colors: _glowColors,
      indices: mesh.indices,
    );
    canvas.drawVertices(glow, BlendMode.dst, _additive);
    glow.dispose();
    canvas.restore();
  }

  void _paintFloorRing(
    Canvas canvas,
    Size size,
    AnatomyFloorRing ring,
    double reveal,
  ) {
    final oval = Rect.fromCenter(
      center: Offset(size.width / 2, size.height - ring.inset),
      width: ring.size.width,
      height: ring.size.height,
    );
    final feet = Vertices.raw(
      VertexMode.triangles,
      _screen,
      indices: _feetIndices,
    );
    canvas
      ..saveLayer(oval.inflate(ring.stroke), Paint())
      ..drawOval(
        oval,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring.stroke
          ..color = ring.color.withValues(alpha: ring.color.a * reveal),
      )
      ..drawVertices(feet, BlendMode.dst, _cutout)
      ..restore();
    feet.dispose();
  }

  static Uint16List _feetOf(AnatomyMesh mesh) {
    final top = mesh.floor + mesh.height * _feetShare;
    final indices = mesh.indices;
    final feet = <int>[];
    for (var i = 0; i < indices.length; i += 3) {
      if (mesh.positions[indices[i] * 3 + 1] > top) continue;
      feet
        ..add(indices[i])
        ..add(indices[i + 1])
        ..add(indices[i + 2]);
    }
    return Uint16List.fromList(feet);
  }

  void trace(AnatomySilhouette silhouette, Size size) {
    silhouette._reset(size.height);
    final weights = mesh.weights;
    for (var v = 0; v < mesh.vertexCount; v++) {
      if (weights[v] > 0) continue;
      silhouette._add(_screen[v * 2], _screen[v * 2 + 1]);
    }
  }

  void _shade(
    AnatomyProjection projection,
    AnatomyShading shading,
    double pulse,
    double focus,
    double reveal,
  ) {
    final palette = _paletteOf(shading.palette);
    final selected = shading.selected?.index ?? -1;
    final glass = shading.glass;
    final rim = shading.rim;
    final glassR = glass.r;
    final glassG = glass.g;
    final glassB = glass.b;
    final rimR = rim.r;
    final rimG = rim.g;
    final rimB = rim.b;
    final positions = mesh.positions;
    final normals = mesh.normals;
    final groups = mesh.groups;
    final weights = mesh.weights;
    final cy = projection.cosYaw;
    final sy = projection.sinYaw;
    final cp = projection.cosPitch;
    final sp = projection.sinPitch;
    final tx = projection.targetX;
    final ty = projection.targetY;
    final tz = projection.targetZ;
    final distance = projection.distance;
    final scale = projection.scale;
    final ox = projection.originX;
    final oy = projection.originY;
    final glowing = shading.glow;
    final pulseBoost = 1 + pulse * _pulseGain * focus;
    final focusTone = (1 + _focusLift * focus) * pulseBoost;
    final focusGlow =
        (_restGlow + (_focusGlow - _restGlow) * focus) * pulseBoost;

    for (var v = 0; v < mesh.vertexCount; v++) {
      final i = v * 3;
      final x0 = positions[i] - tx;
      final y0 = positions[i + 1] - ty;
      final z0 = positions[i + 2] - tz;
      final x1 = cy * x0 + sy * z0;
      final z1 = -sy * x0 + cy * z0;
      final y2 = cp * y0 - sp * z1;
      final z2 = sp * y0 + cp * z1;
      final perspective = distance / (distance - z2) * scale;
      _screen[v * 2] = ox + x1 * perspective;
      _screen[v * 2 + 1] = oy - y2 * perspective;
      _depth[v] = z2;

      final nx0 = normals[i];
      final ny0 = normals[i + 1];
      final nz0 = normals[i + 2];
      final nx = cy * nx0 + sy * nz0;
      final nz1 = -sy * nx0 + cy * nz0;
      final ny = cp * ny0 - sp * nz1;
      final nz = sp * ny0 + cp * nz1;
      _facing[v] = nz;
      final front = nz >= 0;
      final edge = 1 - nz.abs();
      final fresnel = edge * edge;
      final light = math.max(0.0, nx * _lightX + ny * _lightY + nz * _lightZ);
      final crease = _crease[v];
      final shine = front
          ? _shineOf(math.max(0.0, nx * _halfX + ny * _halfY + nz * _halfZ))
          : 0.0;

      final layer = weights[v] > 0 ? _fiber : 1.0;
      var alpha =
          layer *
          (front
              ? _glassFront +
                    _glassRim * fresnel +
                    _glassLight * light +
                    _glassCrease * crease
              : _glassBack +
                    _glassBackRim * fresnel +
                    _glassBackCrease * crease);
      final glassTone = front ? 1 - _glassShade + _glassShade * light : 1.0;
      var r = glassR * glassTone + (rimR - glassR * glassTone) * fresnel;
      var g = glassG * glassTone + (rimG - glassG * glassTone) * fresnel;
      var b = glassB * glassTone + (rimB - glassB * glassTone) * fresnel;
      var gloss = shine * _glassShine;
      var glowAlpha = 0.0;
      var muscleR = 0.0;
      var muscleG = 0.0;
      var muscleB = 0.0;

      final group = groups[v];
      if (group != AnatomyMesh.noGroup) {
        final p = group * _channels;
        var strength = palette[p + 3] * weights[v];
        if (strength > 0) {
          if (group == selected) strength = math.min(1.0, strength);
          final tone =
              (_muscleShade + (1 - _muscleShade) * light) *
              (1 - _muscleCrease * crease) *
              (group == selected ? focusTone : 1);
          muscleR = palette[p];
          muscleG = palette[p + 1];
          muscleB = palette[p + 2];
          final mr =
              muscleR * tone + (rimR - muscleR * tone) * fresnel * _muscleRim;
          final mg =
              muscleG * tone + (rimG - muscleG * tone) * fresnel * _muscleRim;
          final mb =
              muscleB * tone + (rimB - muscleB * tone) * fresnel * _muscleRim;
          final cover = strength * (front ? 1.0 : _muscleBack / _muscleFront);
          r += (mr - r) * cover;
          g += (mg - g) * cover;
          b += (mb - b) * cover;
          alpha += ((front ? _muscleFront : _muscleBack) - alpha) * cover;
          gloss += shine * _muscleShine * strength;
          if (front) {
            glowAlpha =
                strength *
                (group == selected ? focusGlow : _restGlow) *
                (0.4 + 0.6 * light);
          }
        }
      }

      r += (rimR - r) * gloss;
      g += (rimG - g) * gloss;
      b += (rimB - b) * gloss;
      alpha = math.max(alpha, gloss);
      _colors[v] = _pack(math.min(1.0, alpha) * reveal, r, g, b);
      if (glowing) {
        _glowColors[v] = glowAlpha > 0
            ? _pack(
                math.min(1.0, glowAlpha) * reveal,
                muscleR,
                muscleG,
                muscleB,
              )
            : 0;
      }
    }
  }

  void _project(AnatomyProjection projection) {
    final positions = mesh.positions;
    final normals = mesh.normals;
    final cy = projection.cosYaw;
    final sy = projection.sinYaw;
    final cp = projection.cosPitch;
    final sp = projection.sinPitch;
    for (var v = 0; v < mesh.vertexCount; v++) {
      final i = v * 3;
      final x0 = positions[i] - projection.targetX;
      final y0 = positions[i + 1] - projection.targetY;
      final z0 = positions[i + 2] - projection.targetZ;
      final x1 = cy * x0 + sy * z0;
      final z1 = -sy * x0 + cy * z0;
      final y2 = cp * y0 - sp * z1;
      final z2 = sp * y0 + cp * z1;
      final perspective =
          projection.distance / (projection.distance - z2) * projection.scale;
      _screen[v * 2] = projection.originX + x1 * perspective;
      _screen[v * 2 + 1] = projection.originY - y2 * perspective;
      _depth[v] = z2;
      final nz1 = -sy * normals[i] + cy * normals[i + 2];
      _facing[v] = sp * normals[i + 1] + cp * nz1;
    }
  }

  void _sortByDepth() {
    final indices = mesh.indices;
    final triangles = _triangleDepth.length;
    var nearest = double.negativeInfinity;
    var farthest = double.infinity;
    for (var t = 0; t < triangles; t++) {
      final i = t * 3;
      final a = indices[i];
      final b = indices[i + 1];
      final c = indices[i + 2];
      final depth = _depth[a] + _depth[b] + _depth[c];
      _triangleDepth[t] = depth;
      if (depth > nearest) nearest = depth;
      if (depth < farthest) farthest = depth;
    }
    final span = nearest - farthest;
    final toBucket = span <= 0 ? 0.0 : (_buckets - 1) / span;
    _bucketStart.fillRange(0, _bucketStart.length, 0);
    for (var t = 0; t < triangles; t++) {
      final bucket = ((_triangleDepth[t] - farthest) * toBucket).toInt();
      _triangleBucket[t] = bucket;
      _bucketStart[bucket + 1]++;
    }
    for (var k = 0; k < _buckets; k++) {
      _bucketStart[k + 1] += _bucketStart[k];
    }
    for (var t = 0; t < triangles; t++) {
      final slot = _bucketStart[_triangleBucket[t]]++ * 3;
      final i = t * 3;
      _sorted[slot] = indices[i];
      _sorted[slot + 1] = indices[i + 1];
      _sorted[slot + 2] = indices[i + 2];
    }
  }

  AnatomyHit? pick(Offset point, AnatomyCamera camera, Size size) {
    if (size.isEmpty) return null;
    final projection = AnatomyProjection(mesh, camera, size);
    _project(projection);
    final indices = mesh.indices;
    final groups = mesh.groups;
    final px = point.dx;
    final py = point.dy;
    var muscleDepth = double.negativeInfinity;
    _Hit? muscle;
    var surfaceDepth = double.negativeInfinity;
    _Hit? surface;
    for (var t = 0; t < indices.length; t += 3) {
      final a = indices[t];
      final b = indices[t + 1];
      final c = indices[t + 2];
      if (_facing[a] + _facing[b] + _facing[c] <= 0) continue;
      final ax = _screen[a * 2];
      final ay = _screen[a * 2 + 1];
      final bx = _screen[b * 2];
      final by = _screen[b * 2 + 1];
      final cx = _screen[c * 2];
      final cy = _screen[c * 2 + 1];
      if (px < math.min(ax, math.min(bx, cx)) ||
          px > math.max(ax, math.max(bx, cx)) ||
          py < math.min(ay, math.min(by, cy)) ||
          py > math.max(ay, math.max(by, cy))) {
        continue;
      }
      final det = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy);
      if (det.abs() < 1e-9) continue;
      final wa = ((by - cy) * (px - cx) + (cx - bx) * (py - cy)) / det;
      final wb = ((cy - ay) * (px - cx) + (ax - cx) * (py - cy)) / det;
      final wc = 1 - wa - wb;
      if (wa < 0 || wb < 0 || wc < 0) continue;
      final depth = wa * _depth[a] + wb * _depth[b] + wc * _depth[c];
      final hit = _Hit(a, b, c, wa, wb, wc);
      if (depth > surfaceDepth) {
        surfaceDepth = depth;
        surface = hit;
      }
      if (groups[a] != AnatomyMesh.noGroup && depth > muscleDepth) {
        muscleDepth = depth;
        muscle = hit;
      }
    }
    if (muscle != null && muscleDepth >= surfaceDepth - _buried) {
      return AnatomyHit(
        group: MuscleGroup.values[groups[muscle.dominant]],
        point: muscle.blend(mesh.positions),
        normal: muscle.blend(mesh.normals),
      );
    }
    if (surface == null) return null;
    final reach = math.max(_nearReach * projection.scale, _touchSlop);
    final nearest = _nearestMuscle(
      px,
      py,
      reach * reach,
      surfaceDepth - _buried,
    );
    if (nearest < 0) return null;
    return AnatomyHit(
      group: MuscleGroup.values[groups[nearest]],
      point: surface.blend(mesh.positions),
      normal: surface.blend(mesh.normals),
    );
  }

  int _nearestMuscle(double px, double py, double reach, double floor) {
    final groups = mesh.groups;
    var best = -1;
    var bestDistance = reach;
    for (var v = 0; v < mesh.vertexCount; v++) {
      if (groups[v] == AnatomyMesh.noGroup ||
          _facing[v] < _nearFacing ||
          _depth[v] < floor) {
        continue;
      }
      final dx = _screen[v * 2] - px;
      final dy = _screen[v * 2 + 1] - py;
      final distance = dx * dx + dy * dy;
      if (distance < bestDistance) {
        bestDistance = distance;
        best = v;
      }
    }
    return best;
  }

  static Float32List _paletteOf(Map<MuscleGroup, Color> palette) {
    final table = Float32List(MuscleGroup.values.length * _channels);
    for (final entry in palette.entries) {
      final p = entry.key.index * _channels;
      final color = entry.value;
      table[p] = color.r;
      table[p + 1] = color.g;
      table[p + 2] = color.b;
      table[p + 3] = color.a;
    }
    return table;
  }

  static double _shineOf(double facing) {
    final f2 = facing * facing;
    final f4 = f2 * f2;
    final f8 = f4 * f4;
    return f8 * f8 * f8;
  }

  static int _pack(double alpha, double r, double g, double b) =>
      ((alpha * _channel).round().clamp(0, 255) << 24) |
      ((r * _channel).round().clamp(0, 255) << 16) |
      ((g * _channel).round().clamp(0, 255) << 8) |
      (b * _channel).round().clamp(0, 255);
}
