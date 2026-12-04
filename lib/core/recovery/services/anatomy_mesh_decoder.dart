import 'dart:math' as math;
import 'dart:typed_data';

import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';

class AnatomyMeshDecoder {
  AnatomyMeshDecoder._();

  static const int _magic = 0x54414E41;
  static const int _version = 1;
  static const int _headerBytes = 16;
  static const double _normalScale = 127;
  static const double _weightScale = 255;
  static const double _regionWeight = 0.5;
  static const double _sideFacing = 0.25;
  static const int _sideMinimum = 12;

  static AnatomyMesh decode(ByteData data) {
    if (data.getUint32(0, Endian.little) != _magic ||
        data.getUint32(4, Endian.little) != _version) {
      throw const FormatException('Unsupported anatomy mesh');
    }
    final vertexCount = data.getUint32(8, Endian.little);
    final indexCount = data.getUint32(12, Endian.little);
    var offset = _headerBytes;

    final groupCount = data.getUint8(offset++);
    final groupOf = Uint8List(groupCount);
    for (var i = 0; i < groupCount; i++) {
      final length = data.getUint8(offset++);
      final name = String.fromCharCodes(
        data.buffer.asUint8List(data.offsetInBytes + offset, length),
      );
      offset += length;
      groupOf[i] = MuscleGroup.values.byName(name).index;
    }
    offset = (offset + 3) & ~3;

    final positions = Float32List(vertexCount * 3);
    for (var i = 0; i < positions.length; i++) {
      positions[i] = data.getFloat32(offset, Endian.little);
      offset += 4;
    }
    final normals = Float32List(vertexCount * 3);
    for (var i = 0; i < normals.length; i++) {
      normals[i] = data.getInt8(offset++) / _normalScale;
    }
    final groups = Uint8List(vertexCount);
    for (var i = 0; i < vertexCount; i++) {
      final raw = data.getUint8(offset++);
      groups[i] = raw == AnatomyMesh.noGroup ? raw : groupOf[raw];
    }
    final weights = Float32List(vertexCount);
    for (var i = 0; i < vertexCount; i++) {
      weights[i] = data.getUint8(offset++) / _weightScale;
    }
    final cavity = Float32List(vertexCount);
    for (var i = 0; i < vertexCount; i++) {
      cavity[i] = data.getInt8(offset++) / _normalScale;
    }
    offset = (offset + 1) & ~1;
    final indices = Uint16List(indexCount);
    for (var i = 0; i < indexCount; i++) {
      indices[i] = data.getUint16(offset, Endian.little);
      offset += 2;
    }

    var floor = double.infinity;
    var top = double.negativeInfinity;
    var radius = 0.0;
    for (var v = 0; v < vertexCount; v++) {
      final x = positions[v * 3];
      final y = positions[v * 3 + 1];
      final z = positions[v * 3 + 2];
      floor = math.min(floor, y);
      top = math.max(top, y);
      radius = math.max(radius, math.sqrt(x * x + z * z));
    }

    return AnatomyMesh(
      positions: positions,
      normals: normals,
      groups: groups,
      weights: weights,
      cavity: cavity,
      indices: indices,
      floor: floor,
      top: top,
      radius: radius,
      regions: _regionsOf(positions, normals, groups, weights),
    );
  }

  static Map<MuscleGroup, AnatomyRegion> _regionsOf(
    Float32List positions,
    Float32List normals,
    Uint8List groups,
    Float32List weights,
  ) {
    final regions = <MuscleGroup, AnatomyRegion>{};
    for (final group in MuscleGroup.values) {
      final min = [double.infinity, double.infinity, double.infinity];
      final max = [
        double.negativeInfinity,
        double.negativeInfinity,
        double.negativeInfinity,
      ];
      final front = _Centroid();
      final back = _Centroid();
      final frontHalves = [_Centroid(), _Centroid()];
      final backHalves = [_Centroid(), _Centroid()];
      var count = 0;
      for (var v = 0; v < groups.length; v++) {
        if (groups[v] != group.index || weights[v] < _regionWeight) continue;
        count++;
        for (var axis = 0; axis < 3; axis++) {
          final value = positions[v * 3 + axis];
          min[axis] = math.min(min[axis], value);
          max[axis] = math.max(max[axis], value);
        }
        final facing = normals[v * 3 + 2];
        final half = positions[v * 3] >= 0 ? 0 : 1;
        if (facing > _sideFacing) {
          front.add(positions, v);
          frontHalves[half].add(positions, v);
        }
        if (facing < -_sideFacing) {
          back.add(positions, v);
          backHalves[half].add(positions, v);
        }
      }
      if (count == 0) continue;
      regions[group] = AnatomyRegion(
        center: AnatomyPoint(
          (min[0] + max[0]) / 2,
          (min[1] + max[1]) / 2,
          (min[2] + max[2]) / 2,
        ),
        radius:
            math.max(
              max[0] - min[0],
              math.max(max[1] - min[1], max[2] - min[2]),
            ) /
            2,
        front: front.pointOr(_sideMinimum),
        back: back.pointOr(_sideMinimum),
        frontHalves: _pointsOf(frontHalves),
        backHalves: _pointsOf(backHalves),
      );
    }
    return regions;
  }
}

List<AnatomyPoint> _pointsOf(List<_Centroid> halves) => [
  for (final half in halves) ?half.pointOr(AnatomyMeshDecoder._sideMinimum),
];

class _Centroid {
  double x = 0;
  double y = 0;
  double z = 0;
  int count = 0;

  void add(Float32List positions, int vertex) {
    x += positions[vertex * 3];
    y += positions[vertex * 3 + 1];
    z += positions[vertex * 3 + 2];
    count++;
  }

  AnatomyPoint? pointOr(int minimum) {
    if (count < minimum) return null;
    return AnatomyPoint(x / count, y / count, z / count);
  }
}
