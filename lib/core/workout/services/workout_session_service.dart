import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_api.dart';
import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/weight_log_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/services/app_api_client.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/streams/day_bounded_stream.dart';
import 'package:floww/config/utils/streams/shared_replay_stream.dart';
import 'package:floww/core/health/services/health_service.dart';
import 'package:floww/core/workout/models/session_rating.dart';
import 'package:floww/core/workout/models/workout_completion.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/workout/services/workout_metrics.dart';

class WorkoutCompletionResult {
  const WorkoutCompletionResult({
    required this.session,
    required this.flowScoreBefore,
    required this.flowScoreAfter,
    this.hasFlowScore = true,
  });

  final WorkoutSessionEntity session;
  final int flowScoreBefore;
  final int flowScoreAfter;
  final bool hasFlowScore;
}

class WorkoutSessionService extends WorkoutFirestore {
  WorkoutSessionService({HealthService? healthService, AppApiClient? apiClient})
    : _healthService = healthService ?? HealthService(),
      _apiClient = apiClient ?? AppApiClient();

  static const String _loadFailure = 'Could not load your workout sessions.';
  static const String _saveFailure =
      'Could not save your workout. Please try again.';
  static const String _dateField = 'date';
  static const String _startedAtField = 'startedAt';
  static const String _loggedAtField = 'loggedAt';
  static const int recentLimit = 60;
  static const int _metricsBatchSize = 400;
  static const int _heartRateBuckets = 11;
  static const String _notFoundCode = 'NOT_FOUND';
  static const Duration _heartRateTimeout = Duration(seconds: 4);
  static const Duration _writeAckTimeout = Duration(seconds: 6);
  static const Duration _localReadTimeout = Duration(seconds: 5);

  final HealthService _healthService;
  final AppApiClient _apiClient;

  CollectionReference<Map<String, dynamic>> _sessions(String uid) =>
      collectionOf(uid, AppCollection.workoutSessions);

  CollectionReference<Map<String, dynamic>> _weightLogs(String uid) =>
      collectionOf(uid, AppCollection.weightLogs);

  Query<Map<String, dynamic>> _recentSessionsQuery(String uid, DateTime end) =>
      _sessions(uid)
          .where(_startedAtField, isLessThan: AppDateUtils.isoKey(end))
          .orderBy(_startedAtField, descending: true)
          .limit(recentLimit);

  CollectionReference<Map<String, dynamic>> _plans(String uid) =>
      collectionOf(uid, AppCollection.workoutPlans);

  CollectionReference<Map<String, dynamic>> _dailyFlow(String uid) =>
      collectionOf(uid, AppCollection.dailyFlow);

  Stream<List<WorkoutSessionEntity>> watchSessionsFor(DateTime date) {
    final uid = userId;
    if (uid == null) return Stream.value(const []);
    return _sessions(uid)
        .where(_dateField, isEqualTo: AppDateUtils.dateKey(date))
        .snapshots()
        .map(_sessionsOf);
  }

  static final Map<String, SharedReplayStream<List<WorkoutSessionEntity>>>
  _recentStreams = {};

  Stream<List<WorkoutSessionEntity>> watchRecentSessions() {
    final uid = userId;
    if (uid == null) return Stream.value(const []);
    return _recentStreams
        .putIfAbsent(
          uid,
          () => SharedReplayStream(
            () => dayBoundedStream(
              (end) =>
                  _recentSessionsQuery(uid, end).snapshots().map(_sessionsOf),
            ),
            copy: List.of,
          ),
        )
        .stream;
  }

  Stream<WorkoutSessionEntity?> watchSession(String id) {
    final uid = userId;
    if (uid == null) return Stream.value(null);
    return _sessions(uid).doc(id).snapshots().map((document) {
      final data = document.data();
      return data == null ? null : WorkoutSessionEntity.fromJson(data);
    });
  }

  Stream<WorkoutSessionEntity?> watchRemoteSession(String id) {
    final uid = userId;
    if (uid == null) return Stream.value(null);
    return _sessions(uid)
        .doc(id)
        .snapshots()
        .where((document) => !document.metadata.hasPendingWrites)
        .map((document) {
          final data = document.data();
          return data == null ? null : WorkoutSessionEntity.fromJson(data);
        });
  }

  Future<DateTime?> fetchFirstSessionDate() async {
    final uid = userId;
    if (uid == null) return null;
    try {
      final snapshot = await _sessions(
        uid,
      ).orderBy(_startedAtField).limit(1).get();
      final first = snapshot.docs.firstOrNull?.data()[_startedAtField];
      return DateTime.tryParse('$first')?.toLocal();
    } catch (e) {
      debugPrint('fetchFirstSessionDate failed: $e');
      return null;
    }
  }

  Future<List<WorkoutSessionEntity>> loadRecentSessions() async {
    final uid = userId;
    if (uid == null) return const [];
    return guard('loadRecentSessions', _loadFailure, () async {
      final snapshot = await _recentSessionsQuery(uid, endOfToday()).get();
      return _sessionsOf(snapshot);
    });
  }

  Future<List<WorkoutSessionEntity>> loadSessionsBefore(DateTime start) async {
    final uid = userId;
    if (uid == null) return const [];
    return guard('loadSessionsBefore', _loadFailure, () async {
      final snapshot = await _sessions(uid)
          .where(_startedAtField, isLessThan: AppDateUtils.isoKey(start))
          .orderBy(_startedAtField, descending: true)
          .get();
      return _sessionsOf(snapshot);
    });
  }

  Future<WorkoutSessionEntity?> loadSession(String id) async {
    final uid = userId;
    if (uid == null) return null;
    return guard('loadSession', _loadFailure, () async {
      final document = await _sessions(uid).doc(id).get();
      final data = document.data();
      return data == null ? null : WorkoutSessionEntity.fromJson(data);
    });
  }

  Future<WorkoutSessionEntity?> loadInProgressSession(
    DateTime date, {
    DateTime? planDate,
  }) async {
    final uid = userId;
    if (uid == null) return null;
    return guard('loadInProgressSession', _loadFailure, () async {
      final snapshot = await _sessions(
        uid,
      ).where(_dateField, isEqualTo: AppDateUtils.dateKey(date)).get();
      for (final session in _sessionsOf(snapshot)) {
        if (!session.isInProgress) continue;
        if (planDate == null ||
            AppDateUtils.isSameDay(session.scheduledDate, planDate)) {
          return session;
        }
      }
      return null;
    });
  }

  Future<WorkoutSessionEntity> startSession(
    WorkoutPlanEntity plan, {
    DateTime? on,
    bool lookupExisting = true,
    String? state,
  }) async {
    final uid = requireUserId;
    final date = AppDateUtils.dateOnly(on ?? plan.date);
    if (lookupExisting) {
      final existing = await loadInProgressSession(date, planDate: plan.date);
      if (existing != null) return existing;
    }

    final now = DateTime.now();
    final document = _sessions(uid).doc();
    final session = WorkoutSessionEntity(
      id: document.id,
      workoutId: plan.id,
      name: plan.name,
      date: date,
      status: WorkoutSessionStatus.inProgress,
      startedAt: now,
      completedAt: now,
      durationSeconds: 0,
      exercises: plan.exercises,
      focus: plan.focus,
      goal: plan.goal,
      insight: plan.insight,
      programId: plan.programId,
      programLabel: plan.programLabel,
      planDate: AppDateUtils.isSameDay(date, plan.date) ? null : plan.date,
      state: state,
    );

    unawaited(
      guard(
        'startSession',
        _saveFailure,
        () => document.set(session.toJson()),
      ).catchError((Object _) {}),
    );
    return session;
  }

  Future<WorkoutSessionEntity> startExtraSession(WorkoutPlanEntity plan) async {
    final uid = requireUserId;
    final now = DateTime.now();
    final document = _sessions(uid).doc();
    final session = WorkoutSessionEntity(
      id: document.id,
      workoutId: document.id,
      name: plan.name,
      date: AppDateUtils.dateOnly(now),
      status: WorkoutSessionStatus.inProgress,
      startedAt: now,
      completedAt: now,
      durationSeconds: 0,
      exercises: plan.exercises,
      focus: plan.focus,
      goal: plan.goal,
      insight: plan.insight,
      programId: plan.programId,
      programLabel: plan.programLabel,
      isManual: true,
    );
    final write = document.set(session.toJson());
    await guard('startExtraSession', _saveFailure, () async {
      try {
        await write.timeout(_writeAckTimeout);
      } on TimeoutException {
        unawaited(write.catchError((Object _) {}));
      }
    });
    return session;
  }

  Future<WorkoutCompletionResult> logManualSession({
    required String name,
    required List<WorkoutEntryEntity> exercises,
    required int durationSeconds,
  }) async {
    final uid = requireUserId;
    final now = DateTime.now();
    final document = _sessions(uid).doc();
    final session = WorkoutSessionEntity(
      id: document.id,
      workoutId: document.id,
      name: name,
      date: AppDateUtils.dateOnly(now),
      status: WorkoutSessionStatus.inProgress,
      startedAt: now.subtract(Duration(seconds: durationSeconds)),
      completedAt: now,
      durationSeconds: durationSeconds,
      exercises: [
        for (final entry in exercises) entry.withPlannedSetsLogged(now),
      ],
      isTimerPaused: true,
      isManual: true,
    );
    final write = document.set(session.toJson());
    await guard('logManualSession', _saveFailure, () async {
      try {
        await write.timeout(_writeAckTimeout);
      } on TimeoutException {
        unawaited(write.catchError((Object _) {}));
      }
    });
    return completeSession(session, includeHeartRate: false);
  }

  Future<void> saveProgress(WorkoutSessionEntity session) async {
    final uid = requireUserId;
    final totals = WorkoutMetrics.totalsOf(session.exercises);
    await guard(
      'saveProgress',
      _saveFailure,
      () => _sessions(uid).doc(session.id).set({
        'exercises': [for (final entry in session.exercises) entry.toJson()],
        'completedAt': AppDateUtils.isoKey(DateTime.now()),
        'volumeKg': totals.volumeKg,
        'totalSets': totals.totalSets,
        'creditedSets': session.creditedSets,
        'totalReps': totals.totalReps,
        'exerciseCount': totals.exerciseCount,
        ...session.restJson,
      }, SetOptions(merge: true)),
    );
  }

  Future<void> saveTimer(WorkoutSessionEntity session) async {
    final uid = requireUserId;
    await guard(
      'saveTimer',
      _saveFailure,
      () => _sessions(uid).doc(session.id).set({
        ...session.timerJson,
        ...session.restJson,
      }, SetOptions(merge: true)),
    );
  }

  Future<void> restoreSession(WorkoutSessionEntity session) async {
    final uid = requireUserId;
    await guard(
      'restoreSession',
      _saveFailure,
      () => _sessions(uid).doc(session.id).set(session.toJson()),
    );
  }

  Future<void> cancelSession(String id) async {
    final uid = requireUserId;
    await guard(
      'cancelSession',
      _saveFailure,
      () => _sessions(uid).doc(id).delete(),
    );
  }

  Future<WorkoutCompletionResult> completeSession(
    WorkoutSessionEntity session, {
    bool includeHeartRate = true,
  }) async {
    final heartRate = includeHeartRate
        ? await _heartRateSamples(session.startedAt, DateTime.now()).timeout(
            _heartRateTimeout,
            onTimeout: () => const _HeartRateSummary.empty(),
          )
        : const _HeartRateSummary.empty();
    try {
      final data = await _apiClient.post(
        AppApi.completeWorkout,
        body: {
          'sessionId': session.id,
          'durationSeconds': session.durationSeconds,
          'exercises': [for (final entry in session.exercises) entry.toJson()],
          'heartRate': heartRate.toJson(),
        },
      );
      return WorkoutCompletionResult(
        session: WorkoutSessionEntity.fromJson(
          Map<String, dynamic>.from(data['session'] as Map),
        ),
        flowScoreBefore: (data['flowScoreBefore'] as num? ?? 0).toInt(),
        flowScoreAfter: (data['flowScoreAfter'] as num? ?? 0).toInt(),
        hasFlowScore: data['flowHasScore'] as bool? ?? true,
      );
    } on AppApiException catch (e) {
      if (!e.isRetryableOffline && e.code != _notFoundCode) {
        throw WorkoutException(e.message);
      }
      debugPrint('completeSession saving locally: ${e.message}');
      return _completeLocally(session, heartRate);
    }
  }

  Future<WorkoutCompletionResult> _completeLocally(
    WorkoutSessionEntity session,
    _HeartRateSummary heartRate,
  ) async {
    final uid = requireUserId;
    final totals = WorkoutMetrics.totalsOf(session.exercises);
    final reads = await Future.wait<Object>([
      _bodyWeightKg(uid).timeout(
        _localReadTimeout,
        onTimeout: () => WorkoutMetrics.fallbackBodyWeightKg,
      ),
      loadRecentSessions()
          .timeout(_localReadTimeout, onTimeout: () => const [])
          .catchError((Object _) => const <WorkoutSessionEntity>[]),
    ]);
    final bodyWeightKg = reads[0] as double;
    final history = reads[1] as List<WorkoutSessionEntity>;
    final previous = [
      for (final entry in history)
        if (entry.id != session.id && entry.isCompleted) entry,
    ];

    final effort = WorkoutMetrics.effortExercisesOf(session.exercises);
    final muscles = WorkoutMetrics.muscleActivationOf(effort);
    final effect = WorkoutMetrics.trainingEffectOf(
      totals: WorkoutMetrics.totalsOf(effort),
      durationSeconds: session.durationSeconds,
    );
    final records = WorkoutMetrics.personalRecordsOf(
      exercises: session.exercises,
      previousBests: WorkoutMetrics.bestsOf(previous),
    );
    final flow = await _storedFlowScore(uid, date: session.date).timeout(
      _localReadTimeout,
      onTimeout: () => const _FlowScoreChange.none(),
    );

    final payload = <String, dynamic>{
      'status': WorkoutSessionStatus.completed.name,
      'completedAt': AppDateUtils.isoKey(DateTime.now()),
      'durationSeconds': session.durationSeconds,
      'isTimerPaused': true,
      'restEndsAt': null,
      'restRemainingSeconds': 0,
      'currentEntryId': null,
      'exercises': [for (final entry in session.exercises) entry.toJson()],
      'volumeKg': totals.volumeKg,
      'totalSets': totals.totalSets,
      'plannedSets': session.plannedSets,
      'creditedSets': session.creditedSets,
      'totalReps': totals.totalReps,
      'exerciseCount': totals.exerciseCount,
      'caloriesKcal': WorkoutMetrics.caloriesOf(
        totals: totals,
        durationSeconds: session.durationSeconds,
        bodyWeightKg: bodyWeightKg,
      ),
      'trainingEffect': effect,
      'muscleActivation': [for (final muscle in muscles) muscle.toJson()],
      'metricsVersion': WorkoutMetrics.metricsVersion,
      'personalRecords': [for (final record in records) record.toJson()],
      'flowPoints': flow.after - flow.before,
      'flowScoreBefore': flow.before,
      'flowScoreAfter': flow.after,
      if (heartRate.average != null) 'averageHeartRate': heartRate.average,
      if (heartRate.peak != null) 'peakHeartRate': heartRate.peak,
      'heartRateSamples': heartRate.samples,
    };

    final document = {...session.toJson(), ...payload};
    unawaited(
      guard(
        'completeSession',
        _saveFailure,
        () => _sessions(
          uid,
        ).doc(session.id).set(document, SetOptions(merge: true)),
      ).catchError((Object _) {}),
    );

    return WorkoutCompletionResult(
      session: WorkoutSessionEntity.fromJson(document),
      flowScoreBefore: flow.before,
      flowScoreAfter: flow.after,
      hasFlowScore: flow.hasScore,
    );
  }

  Future<void> unlogSession(WorkoutSessionEntity session) async {
    try {
      await _apiClient.post(
        AppApi.unlogWorkout,
        body: {'sessionId': session.id},
      );
    } on AppApiException catch (e) {
      if (!e.isRetryableOffline) throw WorkoutException(e.message);
      debugPrint('unlogSession saving locally: ${e.message}');
      await _unlogLocally(session);
    }
  }

  Future<void> _unlogLocally(WorkoutSessionEntity session) async {
    final uid = requireUserId;
    final plan = _plans(uid).doc(AppDateUtils.dateKey(session.scheduledDate));
    await guard('unlogSession', _saveFailure, () async {
      final stored = await plan.get();
      final batch = firestore.batch();
      batch.delete(_sessions(uid).doc(session.id));
      if (stored.data()?['sessionId'] == session.id) {
        batch.update(plan, {'sessionId': FieldValue.delete()});
      }
      await batch.commit();
    });
  }

  Future<void> updateNotes(String id, String notes) async {
    final uid = requireUserId;
    await guard(
      'updateNotes',
      _saveFailure,
      () =>
          _sessions(uid).doc(id).set({'notes': notes}, SetOptions(merge: true)),
    );
  }

  Future<void> saveRecoveryMood(String id, RecoveryMood mood) async {
    final uid = requireUserId;
    await guard(
      'saveRecoveryMood',
      _saveFailure,
      () => _sessions(
        uid,
      ).doc(id).set({'recoveryMood': mood.name}, SetOptions(merge: true)),
    );
  }

  Future<void> saveSessionFeedback(
    String id, {
    RecoveryMood? mood,
    int? rpe,
    SessionRating? rating,
  }) async {
    final uid = requireUserId;
    final data = <String, Object>{
      if (mood != null) 'recoveryMood': mood.name,
      'rpe': ?rpe,
      if (rating != null) 'rating': rating.name,
    };
    if (data.isEmpty) return;
    await guard(
      'saveSessionFeedback',
      _saveFailure,
      () => _sessions(uid).doc(id).set(data, SetOptions(merge: true)),
    );
  }

  Future<void> refreshMetrics(List<WorkoutSessionEntity> sessions) async {
    final uid = userId;
    if (uid == null) return;
    final stale = [
      for (final session in sessions)
        if (session.isCompleted &&
            session.metricsVersion < WorkoutMetrics.metricsVersion)
          session,
    ];
    if (stale.isEmpty) return;
    await guard('refreshMetrics', _saveFailure, () async {
      for (var start = 0; start < stale.length; start += _metricsBatchSize) {
        final batch = firestore.batch();
        for (final session in stale.skip(start).take(_metricsBatchSize)) {
          final effort = WorkoutMetrics.effortExercisesOf(session.exercises);
          batch.set(_sessions(uid).doc(session.id), {
            'trainingEffect': WorkoutMetrics.trainingEffectOf(
              totals: WorkoutMetrics.totalsOf(effort),
              durationSeconds: session.durationSeconds,
            ),
            'muscleActivation': [
              for (final muscle in WorkoutMetrics.muscleActivationOf(effort))
                muscle.toJson(),
            ],
            'metricsVersion': WorkoutMetrics.metricsVersion,
          }, SetOptions(merge: true));
        }
        await batch.commit();
      }
    });
  }

  Future<void> saveYogaSelfCheck(String id, List<int> ratings) async {
    final uid = requireUserId;
    await guard(
      'saveYogaSelfCheck',
      _saveFailure,
      () => _sessions(uid).doc(id).set({
        'yogaSelfCheck': {
          'ratings': ratings,
          'savedAt': AppDateUtils.isoKey(DateTime.now()),
        },
      }, SetOptions(merge: true)),
    );
  }

  Future<void> addExercise(String id, WorkoutEntryEntity entry) async {
    final uid = requireUserId;
    await guard(
      'addExercise',
      _saveFailure,
      () => _sessions(uid).doc(id).set({
        'exercises': FieldValue.arrayUnion([entry.toJson()]),
      }, SetOptions(merge: true)),
    );
  }

  List<WorkoutSessionEntity> _sessionsOf(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) => parseAll(
    snapshot.docs.map((doc) => doc.data()),
    WorkoutSessionEntity.fromJson,
  )..sort((a, b) => b.startedAt.compareTo(a.startedAt));

  Future<double> _bodyWeightKg(String uid) async {
    try {
      final logs = await _weightLogs(uid)
          .where(_loggedAtField, isLessThan: AppDateUtils.isoKey(endOfToday()))
          .orderBy(_loggedAtField, descending: true)
          .limit(1)
          .get();
      if (logs.docs.isNotEmpty) {
        return WeightLog.fromJson(logs.docs.first.data()).weightKg;
      }
      final onboarding = await firestore
          .collection(AppCollection.onboardingDetails)
          .doc(uid)
          .get();
      final profile = onboarding.data()?['profile'];
      if (profile is Map<String, dynamic>) {
        final weight = (profile['weightKg'] as num?)?.toDouble();
        if (weight != null && weight > 0) return weight;
      }
    } catch (_) {
      return WorkoutMetrics.fallbackBodyWeightKg;
    }
    return WorkoutMetrics.fallbackBodyWeightKg;
  }

  Future<_HeartRateSummary> _heartRateSamples(
    DateTime from,
    DateTime to,
  ) async {
    final samples = await _healthService.fetchHeartRateSamples(from, to);
    if (samples.isEmpty) return const _HeartRateSummary.empty();

    var total = 0;
    var peak = samples.first;
    for (final sample in samples) {
      total += sample;
      if (sample > peak) peak = sample;
    }
    return _HeartRateSummary(
      average: (total / samples.length).round(),
      peak: peak,
      samples: _downsample(samples),
    );
  }

  static List<int> _downsample(List<int> samples) {
    if (samples.length <= _heartRateBuckets) return samples;
    final step = samples.length / _heartRateBuckets;
    return [
      for (var index = 0; index < _heartRateBuckets; index++)
        samples[(index * step).floor().clamp(0, samples.length - 1)],
    ];
  }

  Future<_FlowScoreChange> _storedFlowScore(
    String uid, {
    required DateTime date,
  }) async {
    try {
      final stored = await _dailyFlow(
        uid,
      ).doc(AppDateUtils.dateKey(date)).get();
      final data = stored.data();
      if (data == null) return const _FlowScoreChange.none();
      final entry = DailyFlowEntry.fromJson(data);
      return _FlowScoreChange(entry.score, entry.score, entry.hasScore);
    } catch (_) {
      return const _FlowScoreChange.none();
    }
  }
}

class _HeartRateSummary {
  const _HeartRateSummary({
    required this.average,
    required this.peak,
    required this.samples,
  });

  const _HeartRateSummary.empty()
    : average = null,
      peak = null,
      samples = const [];

  final int? average;
  final int? peak;
  final List<int> samples;

  Map<String, dynamic> toJson() => {
    if (average != null && average! > 0) 'average': average,
    if (peak != null && peak! > 0) 'peak': peak,
    'samples': samples,
  };
}

class _FlowScoreChange {
  const _FlowScoreChange(this.before, this.after, this.hasScore);

  const _FlowScoreChange.none() : before = 0, after = 0, hasScore = false;

  final int before;
  final int after;
  final bool hasScore;
}
