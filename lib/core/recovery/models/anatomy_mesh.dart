import 'dart:typed_data';

import 'package:floww/core/recovery/models/muscle_group.dart';

class AnatomyPoint {
  const AnatomyPoint(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;
}

class AnatomyRegion {
  const AnatomyRegion({
    required this.center,
    required this.radius,
    this.front,
    this.back,
    this.frontHalves = const [],
    this.backHalves = const [],
  });

  final AnatomyPoint center;
  final double radius;
  final AnatomyPoint? front;
  final AnatomyPoint? back;
  final List<AnatomyPoint> frontHalves;
  final List<AnatomyPoint> backHalves;
}

class AnatomyMesh {
  const AnatomyMesh({
    required this.positions,
    required this.normals,
    required this.groups,
    required this.weights,
    required this.cavity,
    required this.indices,
    required this.floor,
    required this.top,
    required this.radius,
    required this.regions,
  });

  static const int noGroup = 255;

  final Float32List positions;
  final Float32List normals;
  final Uint8List groups;
  final Float32List weights;
  final Float32List cavity;
  final Uint16List indices;
  final double floor;
  final double top;
  final double radius;
  final Map<MuscleGroup, AnatomyRegion> regions;

  int get vertexCount => groups.length;

  double get height => top - floor;

  double get centerY => (top + floor) / 2;
}
