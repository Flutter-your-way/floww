import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_body_side.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/services/anatomy_mesh_decoder.dart';
import 'package:floww/core/recovery/services/muscle_map_data.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';
import 'package:floww/core/recovery/services/muscle_recovery_service.dart';
import 'package:floww/core/recovery/view_models/muscle_recovery_view_model.dart';
import 'package:floww/core/recovery/views/muscle_recovery_view.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_camera.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_figure.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_motion.dart';
import 'package:floww/core/recovery/widgets/anatomy/anatomy_renderer.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/navigation/services/navigation_service.dart';

import 'support/test_app.dart';

class _StubSessionService implements WorkoutSessionService {
  _StubSessionService(this.sessions);

  final List<WorkoutSessionEntity> sessions;

  @override
  Stream<List<WorkoutSessionEntity>> watchRecentSessions() =>
      Stream.value(sessions);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

WorkoutSessionEntity _session(List<MuscleShareEntry> muscles) {
  final completedAt = DateTime.now().subtract(const Duration(hours: 2));
  return WorkoutSessionEntity(
    id: 'session',
    workoutId: 'session',
    name: 'session',
    date: completedAt,
    status: WorkoutSessionStatus.completed,
    startedAt: completedAt.subtract(const Duration(hours: 1)),
    completedAt: completedAt,
    durationSeconds: 3600,
    exercises: const [],
    trainingEffect: 4.2,
    muscleActivation: muscles,
  );
}

int _mostFacingVertex(
  AnatomyMesh mesh,
  MuscleGroup group,
  MuscleBodySide side,
) {
  final facing = side == MuscleBodySide.front ? 1.0 : -1.0;
  var best = -1;
  var bestFacing = double.negativeInfinity;
  for (var v = 0; v < mesh.vertexCount; v++) {
    if (mesh.groups[v] != group.index || mesh.weights[v] < 1) continue;
    final value = mesh.normals[v * 3 + 2] * facing;
    if (value > bestFacing) {
      bestFacing = value;
      best = v;
    }
  }
  return best;
}

int _visibleVertex(AnatomyMesh mesh, MuscleGroup group, MuscleBodySide side) {
  final facing = side == MuscleBodySide.front ? 1.0 : -1.0;
  final candidates = [
    for (var v = 0; v < mesh.vertexCount; v++)
      if (mesh.groups[v] == group.index &&
          mesh.positions[v * 3] > 0 &&
          mesh.normals[v * 3 + 2] * facing > 0.5)
        v,
  ];
  var cx = 0.0;
  var cy = 0.0;
  for (final v in candidates) {
    cx += mesh.positions[v * 3] / candidates.length;
    cy += mesh.positions[v * 3 + 1] / candidates.length;
  }
  var best = -1;
  var bestDistance = double.infinity;
  for (final v in candidates) {
    final dx = mesh.positions[v * 3] - cx;
    final dy = mesh.positions[v * 3 + 1] - cy;
    final distance = dx * dx + dy * dy;
    if (distance < bestDistance) {
      bestDistance = distance;
      best = v;
    }
  }
  return best;
}

Offset _projectVertex(
  AnatomyMesh mesh,
  AnatomyCamera camera,
  Size size,
  int v,
) {
  return AnatomyProjection(mesh, camera, size).project(
    AnatomyPoint(
      mesh.positions[v * 3],
      mesh.positions[v * 3 + 1],
      mesh.positions[v * 3 + 2],
    ),
  );
}

Future<void> _frames(WidgetTester tester, Duration duration) async {
  const frame = Duration(milliseconds: 16);
  for (var t = Duration.zero; t < duration; t += frame) {
    await tester.pump(frame);
  }
}

void _run(AnatomyMotion motion, {int frames = 360}) {
  for (var i = 0; i < frames; i++) {
    motion.step(1 / 60);
  }
}

Future<void> _loadFonts() async {
  for (final entry in const {
    'HankenGrotesk': 'assets/fonts/HankenGrotesk-VariableFont_wght.ttf',
    'PlusJakartaSans': 'assets/fonts/PlusJakartaSans-VariableFont_wght.ttf',
  }.entries) {
    final loader = FontLoader(entry.key)
      ..addFont(
        Future.value(File(entry.value).readAsBytesSync().buffer.asByteData()),
      );
    await loader.load();
  }
}

void main() {
  late AnatomyMesh mesh;

  setUpAll(() async {
    await _loadFonts();
    final bytes = File('assets/models/anatomy.bin').readAsBytesSync();
    mesh = AnatomyMeshDecoder.decode(bytes.buffer.asByteData());
  });

  test('anatomy model is a valid mesh covering every muscle group', () {
    expect(mesh.vertexCount, greaterThan(10000));
    expect(mesh.indices.length % 3, 0);
    expect(mesh.indices.every((index) => index < mesh.vertexCount), isTrue);
    expect(mesh.regions.keys.toSet(), MuscleGroup.values.toSet());
    expect(mesh.height, closeTo(165, 3));
  });

  test('picking a visible muscle returns that muscle from either side', () {
    const size = Size(300, 600);
    final renderer = AnatomyRenderer.of(mesh);
    for (final side in MuscleBodySide.values) {
      final camera = AnatomyCamera(yaw: AnatomyCamera.yawOf(side));
      for (final group in MuscleMapData.visibleGroups[side]!) {
        final vertex = _visibleVertex(mesh, group, side);
        final point = _projectVertex(mesh, camera, size, vertex);
        expect(
          renderer.pick(point, camera, size)?.group,
          group,
          reason: '$group on $side',
        );
      }
    }
    expect(
      renderer.pick(const Offset(4, 4), const AnatomyCamera(), size),
      isNull,
    );
  });

  test('tapping the head selects nothing', () {
    const size = Size(300, 600);
    final renderer = AnatomyRenderer.of(mesh);
    for (final side in MuscleBodySide.values) {
      final camera = AnatomyCamera(yaw: AnatomyCamera.yawOf(side));
      final projection = AnatomyProjection(mesh, camera, size);
      final heights = side == MuscleBodySide.front
          ? const [0.88, 0.9, 0.92, 0.95]
          : const [0.96, 0.98];
      for (final height in heights) {
        final head = projection.project(
          AnatomyPoint(0, mesh.height * height, 0),
        );
        expect(
          renderer.pick(head, camera, size),
          isNull,
          reason: '$side at $height',
        );
      }
    }
  });

  test('a card figure springs back home after a fling', () {
    final motion = AnatomyMotion(yaw: math.pi)
      ..hold()
      ..rotate(1.4, 0)
      ..release(yawVelocity: 6, home: math.pi);
    _run(motion);
    expect(motion.yaw, closeTo(math.pi, 1e-3));
    expect(motion.isSettled, isTrue);
  });

  test('a free figure coasts, stays where it stops and levels its tilt', () {
    final motion = AnatomyMotion(yaw: 0)
      ..hold()
      ..rotate(0.5, 0.4)
      ..release(yawVelocity: 3);
    _run(motion);
    expect(motion.yaw, greaterThan(1.5));
    expect(motion.camera.pitch, 0);
    expect(motion.isSettled, isTrue);
  });

  test('a close-up flies to the muscle and back out to the body', () {
    final body = AnatomyFrame.body(mesh);
    final glutes = AnatomyFrame.region(
      mesh.regions[MuscleGroup.glutes]!,
      margin: AnatomyFrame.closeUpMargin,
    );
    final motion = AnatomyMotion(yaw: math.pi)
      ..scale(1.8, const Offset(20, 10))
      ..frameTo(
        glutes,
        from: body,
        close: true,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    _run(motion, frames: 60);
    expect(motion.camera.frame, glutes);
    expect(motion.closeness, 1);
    expect(motion.zoom, 1);
    expect(motion.isSettled, isTrue);
    motion.frameTo(
      body,
      from: body,
      close: false,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
    _run(motion, frames: 60);
    expect(motion.camera.frame, body);
    expect(motion.closeness, 0);
  });

  test('a close-up only ever zooms in, and back out only ever zooms out', () {
    const size = Size(393, 560);
    final body = AnatomyFrame.body(mesh);
    double scaleOf(AnatomyMotion motion) =>
        AnatomyProjection(mesh, motion.camera, size).scale;
    for (final group in MuscleGroup.values) {
      final closeUp = AnatomyFrame.closeUp(mesh, mesh.regions[group]!);
      final motion = AnatomyMotion(yaw: 0);
      for (final (target, rising) in [(closeUp, true), (body, false)]) {
        motion.frameTo(
          target,
          from: body,
          close: rising,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOutCubic,
        );
        var previous = scaleOf(motion);
        for (var i = 0; i < 60; i++) {
          motion.step(1 / 60);
          final scale = scaleOf(motion);
          expect(
            rising ? scale >= previous - 1e-9 : scale <= previous + 1e-9,
            isTrue,
            reason: '$group ${rising ? 'in' : 'out'} at frame $i',
          );
          previous = scale;
        }
      }
    }
  });

  test('seeking a side takes the shortest way round', () {
    final motion = AnatomyMotion(yaw: math.pi * 2 - 0.3)..seek(0);
    _run(motion);
    expect(motion.yaw, closeTo(math.pi * 2, 1e-3));
  });

  testWidgets('recovery body rotates to the back and selects tapped muscles', (
    tester,
  ) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('haptic_feedback'),
          (call) async => false,
        );
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final viewModel = MuscleRecoveryViewModel(
      MuscleRecoveryService(
        sessionService: _StubSessionService([
          _session(const [
            MuscleShareEntry(name: 'Chest', share: 0.9),
            MuscleShareEntry(name: 'Quadriceps', share: 0.7),
            MuscleShareEntry(name: 'Glutes', share: 0.8),
          ]),
        ]),
      ),
      MuscleMapService(),
    );
    await tester.pumpWidget(
      TestApp(
        navigatorKey: NavigationService.navigatorKey,
        home: ChangeNotifierProvider<MuscleRecoveryViewModel>.value(
          value: viewModel,
          child: const MuscleRecoveryView(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _frames(tester, const Duration(seconds: 2));
    expect(find.byType(AnatomyFigure), findsOneWidget);
    expect(viewModel.selected?.group, MuscleGroup.chest);

    final area = tester.getRect(find.byType(AnatomyFigure));
    final quads = _mostFacingVertex(
      mesh,
      MuscleGroup.quadriceps,
      MuscleBodySide.front,
    );
    await tester.tapAt(
      area.topLeft +
          _projectVertex(mesh, const AnatomyCamera(), area.size, quads),
    );
    await tester.pump();
    expect(viewModel.selected?.group, MuscleGroup.quadriceps);

    final drag = await tester.startGesture(area.center);
    for (var i = 0; i < 30; i++) {
      await drag.moveBy(const Offset(10, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await drag.up();
    expect(viewModel.side, MuscleBodySide.back);
    expect(viewModel.selected?.group, MuscleGroup.quadriceps);
    await _frames(tester, const Duration(seconds: 3));

    await tester.tap(find.text('Front'));
    await _frames(tester, const Duration(seconds: 2));
    expect(viewModel.side, MuscleBodySide.front);
    await tester.tap(find.text('Back'));
    await _frames(tester, const Duration(seconds: 2));
    expect(viewModel.side, MuscleBodySide.back);
    expect(viewModel.selected?.group, MuscleGroup.glutes);
    expect(tester.takeException(), isNull);
  });
}
