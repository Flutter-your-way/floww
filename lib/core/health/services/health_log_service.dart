import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/streams/day_bounded_stream.dart';
import 'package:floww/core/flow_score/models/flow_check_in.dart';
import 'package:floww/core/health/models/health_snapshot.dart';
import 'package:floww/core/health/services/health_service.dart';

class HealthLogService {
  HealthLogService();

  static const String _dateField = 'date';
  static const String _sourcesField = 'sources';
  static const String _sleepField = 'sleepMinutes';
  static const String _syncedAtField = 'syncedAt';
  static const String _checkInField = 'checkIn';
  static const String manualSourceId = 'manual';

  FirebaseAuth get _auth => FirebaseAuth.instance;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  String? get userId {
    try {
      return _auth.currentUser?.uid;
    } catch (e) {
      debugPrint('Firebase unavailable, skipping health logs: $e');
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> _logs(String uid) => _firestore
      .collection(AppCollection.users)
      .doc(uid)
      .collection(AppCollection.healthLogs);

  Stream<List<HealthDayLog>> watchDays(DateTime from) {
    final uid = userId;
    if (uid == null) return Stream.value(const []);
    return dayBoundedStream(
      (end) => _logs(uid)
          .where(
            _dateField,
            isGreaterThanOrEqualTo: AppDateUtils.dateKey(from),
            isLessThan: AppDateUtils.dateKey(end),
          )
          .orderBy(_dateField)
          .snapshots()
          .map((snapshot) => _parseAll(snapshot.docs.map((doc) => doc.data()))),
    );
  }

  Future<void> saveSnapshot(HealthSnapshot snapshot, {DateTime? date}) async {
    final uid = userId;
    if (uid == null || !snapshot.hasData) return;

    final day = AppDateUtils.dateOnly(date ?? DateTime.now());
    final log = HealthDayLog(
      date: day,
      steps: snapshot.steps,
      activeCaloriesKcal: snapshot.activeCaloriesKcal,
      sleepMinutes: snapshot.sleepMinutes,
      workoutCount: snapshot.workoutCount,
      syncedAt: snapshot.syncedAt ?? DateTime.now(),
      restingHeartRate: snapshot.restingHeartRate,
      hrvMs: snapshot.hrvMs,
      workoutMinutes: snapshot.workoutMinutes,
      workoutTrimp: snapshot.workoutTrimp,
    );

    final json = log.toJson();
    final source = HealthService.sourceId;

    try {
      await _logs(uid).doc(AppDateUtils.dateKey(day)).set(
        {
          ...json,
          _sourcesField: {source: json},
        },
        SetOptions(
          mergeFields: [
            ...json.keys,
            FieldPath([_sourcesField, source]),
          ],
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('saveSnapshot failed: $e\n$stackTrace');
    }
  }

  Future<HealthSleepRecord> loadSleep(DateTime date) async {
    final uid = userId;
    if (uid == null) return const HealthSleepRecord(minutes: 0);
    final document = await _logs(uid).doc(AppDateUtils.dateKey(date)).get();
    final data = document.data() ?? const <String, dynamic>{};
    final sources = data[_sourcesField];
    final manual = sources is Map ? sources[manualSourceId] : null;
    return HealthSleepRecord(
      minutes: (data[_sleepField] as num? ?? 0).toInt(),
      manualMinutes: manual is Map
          ? (manual[_sleepField] as num?)?.toInt()
          : null,
    );
  }

  Future<void> saveSleep(DateTime date, HealthSleepRecord record) async {
    final uid = userId;
    if (uid == null) throw StateError('Please sign in again.');
    final day = AppDateUtils.dateOnly(date);
    final syncedAt = AppDateUtils.isoKey(DateTime.now());
    final manualMinutes = record.manualMinutes;
    await _logs(uid).doc(AppDateUtils.dateKey(day)).set({
      _dateField: AppDateUtils.dateKey(day),
      _sleepField: record.minutes,
      _syncedAtField: syncedAt,
      _sourcesField: {
        manualSourceId: manualMinutes == null
            ? FieldValue.delete()
            : {_sleepField: manualMinutes, _syncedAtField: syncedAt},
      },
    }, SetOptions(merge: true));
  }

  Future<void> saveCheckIn(DateTime date, FlowCheckIn checkIn) async {
    final uid = userId;
    if (uid == null) throw StateError('Please sign in again.');
    final day = AppDateUtils.dateOnly(date);
    final doc = _logs(uid).doc(AppDateUtils.dateKey(day));
    final existing = await doc.get();
    await doc.set({
      _dateField: AppDateUtils.dateKey(day),
      if (!existing.exists || existing.data()?[_syncedAtField] == null)
        _syncedAtField: AppDateUtils.isoKey(DateTime.now()),
      _checkInField: checkIn.toJson(),
    }, SetOptions(merge: true));
  }

  List<HealthDayLog> _parseAll(Iterable<Map<String, dynamic>> documents) {
    final logs = <HealthDayLog>[];
    for (final json in documents) {
      try {
        logs.add(HealthDayLog.fromJson(json));
      } catch (e) {
        debugPrint('Skipped unreadable health log ${json['date']}: $e');
      }
    }
    return logs;
  }
}

class HealthSleepRecord {
  const HealthSleepRecord({required this.minutes, this.manualMinutes});

  final int minutes;
  final int? manualMinutes;
}
