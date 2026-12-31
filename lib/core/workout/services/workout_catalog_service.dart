import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/training_content/services/training_content.dart';
import 'package:floww/core/workout/models/exercise.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';

class WorkoutCatalogService extends WorkoutFirestore {
  WorkoutCatalogService();

  static const String _loadFailure = 'Could not load your exercise library.';

  static final Map<String, Future<void>> _seeding = {};
  static final Map<String, Set<ValueChanged<double>>> _seedListeners = {};
  static const int _seedChunkSize = 60;
  static const Duration _seedStepTimeout = Duration(seconds: 45);
  static const String _saveFailure =
      'Could not save this exercise. Please try again.';
  static const String _programSaveFailure =
      'Could not save this program. Please try again.';

  static const int _customSets = 3;
  static const int _customReps = 10;
  static const int _customSeconds = 30;
  static const int _customRestSeconds = 60;
  static const int _customReserve = 2;
  static const double _customWeightKg = 20;

  CollectionReference<Map<String, dynamic>> _exercises(String uid) =>
      collectionOf(uid, AppCollection.workoutExercises);

  CollectionReference<Map<String, dynamic>> _programs(String uid) =>
      collectionOf(uid, AppCollection.workoutPrograms);

  Future<void> ensureSeeded({ValueChanged<double>? onProgress}) {
    final uid = userId;
    if (uid == null) {
      onProgress?.call(1);
      return Future.value();
    }
    if (onProgress != null) (_seedListeners[uid] ??= {}).add(onProgress);
    return _seeding.putIfAbsent(
      uid,
      () => _seed(uid).whenComplete(() {
        _seeding.remove(uid);
        _seedListeners.remove(uid);
      }),
    );
  }

  void _reportSeed(String uid, double fraction) {
    for (final listener in [...?_seedListeners[uid]]) {
      listener(fraction);
    }
  }

  Future<void> _seed(String uid) async {
    await guard('ensureSeeded', _loadFailure, () async {
      final state = await stateDoc(uid).get().timeout(_seedStepTimeout);
      final stored = WorkoutStateEntity.fromJson(state.data() ?? const {});
      if (stored.catalogVersion >= WorkoutCatalogData.version) {
        _reportSeed(uid, 1);
        return;
      }

      final (exercises, programs) = TrainingContent.asBundled(
        () => (WorkoutCatalogData.exercises, WorkoutCatalogData.programs),
      );
      final writes = <void Function(WriteBatch batch)>[
        for (final exercise in exercises)
          (batch) => batch.set(
            _exercises(uid).doc(exercise.id),
            exercise.toCatalogJson(),
            SetOptions(merge: true),
          ),
        for (final program in programs)
          (batch) =>
              batch.set(_programs(uid).doc(program.id), program.toJson()),
      ];
      final commits = <Future<void>>[
        for (var i = 0; i < writes.length; i += _seedChunkSize)
          _commitChunk(writes.skip(i).take(_seedChunkSize)),
      ];
      _reportSeed(uid, 0);
      for (var i = 0; i < commits.length; i++) {
        await commits[i].timeout(_seedStepTimeout);
        _reportSeed(uid, (i + 1) / (commits.length + 1));
      }

      final finish = firestore.batch();
      unlockInto(finish, uid, await _programExerciseIds(uid, stored));
      finish.set(stateDoc(uid), {
        'catalogVersion': WorkoutCatalogData.version,
      }, SetOptions(merge: true));
      await finish.commit().timeout(_seedStepTimeout);
      _reportSeed(uid, 1);
    });
  }

  Map<String, dynamic> _addedJsonOf(String id) =>
      WorkoutCatalogData.isAddedByContent(id)
      ? WorkoutCatalogData.entryOf(id)!.toCatalogJson()
      : const {};

  Stream<List<T>> _live<T>(
    Stream<List<T>> stored,
    List<T> Function(List<T> items) resolve,
  ) {
    List<T>? latest;
    StreamSubscription<List<T>>? source;
    StreamSubscription<void>? content;
    late final StreamController<List<T>> controller;
    controller = StreamController(
      onListen: () {
        source = stored.listen(
          (items) {
            latest = items;
            controller.add(resolve(items));
          },
          onError: controller.addError,
          onDone: () {
            content?.cancel();
            controller.close();
          },
        );
        content = TrainingContent.changes.listen((_) {
          final items = latest;
          if (items != null) controller.add(resolve(items));
        });
      },
      onCancel: () async {
        await content?.cancel();
        await source?.cancel();
      },
    );
    return controller.stream;
  }

  Future<void> _commitChunk(Iterable<void Function(WriteBatch batch)> writes) {
    final batch = firestore.batch();
    for (final write in writes) {
      write(batch);
    }
    return batch.commit();
  }

  void unlockInto(WriteBatch batch, String uid, Iterable<String> exerciseIds) {
    for (final id in exerciseIds.toSet()) {
      if (!WorkoutCatalogData.isPool(id)) continue;
      batch.set(_exercises(uid).doc(id), {
        ..._addedJsonOf(id),
        'isUnlocked': true,
      }, SetOptions(merge: true));
    }
  }

  Future<Set<String>> _programExerciseIds(
    String uid,
    WorkoutStateEntity state,
  ) async {
    final programIds = {?state.activeProgram?.id, ?state.generatedProgramId};
    final ids = <String>{};
    for (final programId in programIds) {
      final document = await _programs(uid).doc(programId).get();
      final data = document.data();
      if (data == null) continue;
      ids.addAll(WorkoutProgramEntity.fromJson(data).exerciseIds);
    }
    return ids;
  }

  Stream<List<ExerciseCatalogEntry>> watchExercises() {
    final uid = userId;
    if (uid == null) return Stream.value(const []);
    return _live(
      _exercises(uid)
          .orderBy('name')
          .snapshots()
          .map(
            (snapshot) => parseAll(
              snapshot.docs.map((doc) => doc.data()),
              ExerciseCatalogEntry.fromJson,
            ),
          ),
      WorkoutCatalogData.liveExercises,
    );
  }

  Future<List<ExerciseCatalogEntry>> loadExercises() async {
    final uid = userId;
    if (uid == null) return const [];
    return guard('loadExercises', _loadFailure, () async {
      final snapshot = await _exercises(uid).orderBy('name').get();
      return WorkoutCatalogData.liveExercises(
        parseAll(
          snapshot.docs.map((doc) => doc.data()),
          ExerciseCatalogEntry.fromJson,
        ),
      );
    });
  }

  Future<ExerciseCatalogEntry?> exerciseById(String id) async {
    final uid = userId;
    if (uid == null) return null;
    return guard('exerciseById', _loadFailure, () async {
      final document = await _exercises(uid).doc(id).get();
      final data = document.data();
      if (data == null || data['name'] == null) {
        return WorkoutCatalogData.isAddedByContent(id)
            ? WorkoutCatalogData.entryOf(id)
            : null;
      }
      return WorkoutCatalogData.liveExercise(
        ExerciseCatalogEntry.fromJson(data),
      );
    });
  }

  Future<void> setAdded(String id, bool isAdded) async {
    final uid = requireUserId;
    await guard(
      'setAdded',
      _saveFailure,
      () => _exercises(uid).doc(id).set({
        ..._addedJsonOf(id),
        'isAdded': isAdded,
      }, SetOptions(merge: true)),
    );
  }

  static ExerciseCatalogEntry customEntry({
    required String id,
    required String name,
    required MuscleGroup group,
    required Equipment equipment,
    bool isTimed = false,
  }) => ExerciseCatalogEntry(
    id: id,
    name: name,
    group: group,
    equipment: equipment,
    met: _metOf(group, equipment),
    muscleShares: {group.label: 1},
    defaultSets: _customSets,
    defaultReps: isTimed ? _customSeconds : _customReps,
    defaultRestSeconds: _customRestSeconds,
    defaultRepsInReserve: _customReserve,
    defaultWeightKg: equipment == Equipment.bodyweight ? null : _customWeightKg,
    isCustom: true,
    isAdded: true,
    trackingMode: isTimed ? TrackingMode.duration : TrackingMode.reps,
  );

  void createInto(
    WriteBatch batch,
    String uid,
    List<ExerciseCatalogEntry> exercises,
  ) {
    for (final exercise in exercises) {
      batch.set(_exercises(uid).doc(exercise.id), exercise.toJson());
    }
  }

  Future<void> createCustomExercise({
    required String name,
    required MuscleGroup group,
    required Equipment equipment,
  }) async {
    final uid = requireUserId;
    final document = _exercises(uid).doc();
    final exercise = customEntry(
      id: document.id,
      name: name,
      group: group,
      equipment: equipment,
    );
    await guard(
      'createCustomExercise',
      _saveFailure,
      () => document.set(exercise.toJson()),
    );
  }

  Stream<List<WorkoutProgramEntity>> watchPrograms() {
    final uid = userId;
    if (uid == null) return Stream.value(const []);
    return _live(
      _programs(uid)
          .orderBy('name')
          .snapshots()
          .map(
            (snapshot) => parseAll(
              snapshot.docs.map((doc) => doc.data()),
              WorkoutProgramEntity.fromJson,
            ),
          ),
      WorkoutCatalogData.livePrograms,
    );
  }

  String newProgramId() => _programs(requireUserId).doc().id;

  Future<void> saveProgram(WorkoutProgramEntity program) async {
    final uid = requireUserId;
    await guard(
      'saveProgram',
      _programSaveFailure,
      () => _programs(uid).doc(program.id).set(program.toJson()),
    );
  }

  Future<void> deleteProgram(String id) async {
    final uid = requireUserId;
    await guard(
      'deleteProgram',
      _programSaveFailure,
      () => _programs(uid).doc(id).delete(),
    );
  }

  Future<WorkoutProgramEntity?> programById(String id) async {
    final uid = userId;
    if (uid == null) return null;
    return guard('programById', _loadFailure, () async {
      final document = await _programs(uid).doc(id).get();
      final data = document.data();
      if (data == null) return WorkoutCatalogData.programOf(id);
      return WorkoutCatalogData.liveProgram(
        WorkoutProgramEntity.fromJson(data),
      );
    });
  }

  static double _metOf(MuscleGroup group, Equipment equipment) {
    if (group == MuscleGroup.cardio) return 7;
    if (equipment == Equipment.bodyweight) return 4;
    return 5;
  }
}
