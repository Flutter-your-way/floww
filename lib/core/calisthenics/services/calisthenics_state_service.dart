import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/core/calisthenics/models/cal_user_state.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';

class CalisthenicsStateService extends WorkoutFirestore {
  CalisthenicsStateService();

  static const String docId = 'calisthenics';

  Future<CalUserState> load() async {
    final uid = userId;
    if (uid == null) return CalUserState.empty;
    try {
      final snapshot = await collectionOf(
        uid,
        AppCollection.workoutState,
      ).doc(docId).get();
      return CalUserState.fromMap(snapshot.data());
    } catch (error) {
      debugPrint('loadCalisthenicsState failed: $error');
      return CalUserState.empty;
    }
  }

  Future<void> save(CalUserState state) => guard(
    'saveCalisthenicsState',
    'Could not save your calisthenics progress.',
    () => collectionOf(
      requireUserId,
      AppCollection.workoutState,
    ).doc(docId).set(state.toMap()),
  );

  Future<CalUserState> recordStages(Map<String, int> stages) async {
    final state = await load();
    if (stages.isEmpty) return state;
    final now = DateTime.now();
    final next = state.copyWith(
      stages: {
        ...state.stages,
        for (final entry in stages.entries)
          entry.key: CalStageRecord(stage: entry.value, updatedAt: now),
      },
    );
    await save(next);
    return next;
  }
}
