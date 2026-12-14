import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/core/gym/models/gym_placement_record.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';

class GymStateService extends WorkoutFirestore {
  GymStateService();

  static const String docId = 'gym';

  Future<GymPlacementRecord> load() async {
    final uid = userId;
    if (uid == null) return GymPlacementRecord.empty;
    try {
      final snapshot = await collectionOf(
        uid,
        AppCollection.workoutState,
      ).doc(docId).get();
      return GymPlacementRecord.fromMap(snapshot.data());
    } catch (error) {
      debugPrint('loadGymState failed: $error');
      return GymPlacementRecord.empty;
    }
  }

  Future<void> save(GymPlacementRecord record) => guard(
    'saveGymState',
    'Could not save your gym placement.',
    () => collectionOf(
      requireUserId,
      AppCollection.workoutState,
    ).doc(docId).set(record.toMap()),
  );
}
