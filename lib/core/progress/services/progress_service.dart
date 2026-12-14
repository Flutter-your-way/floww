import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/habit_day_log_entity.dart';
import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/entities/progress_state_entity.dart';
import 'package:floww/config/entities/weight_log_entity.dart';
import 'package:floww/config/entities/workout_session_log_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/streams/combine_latest.dart';
import 'package:floww/config/utils/streams/day_bounded_stream.dart';
import 'package:floww/core/health/services/health_log_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/workout/services/workout_program_service.dart';

class ProgressException implements Exception {
  ProgressException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProgressGoals {
  const ProgressGoals({
    this.startWeightKg,
    this.targetWeightKg,
    this.flowBaseline,
    this.sleepTargetHours,
  });

  static const empty = ProgressGoals();

  factory ProgressGoals.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>?;
    final goals = json['goalsActivity'] as Map<String, dynamic>?;
    final blueprint = json['blueprint'] as Map<String, dynamic>?;
    final targets = json['targetsPermissions'] as Map<String, dynamic>?;
    return ProgressGoals(
      startWeightKg: (profile?['weightKg'] as num?)?.toDouble(),
      targetWeightKg: (goals?['targetWeightKg'] as num?)?.toDouble(),
      flowBaseline: (blueprint?['flowScore'] as num?)?.round(),
      sleepTargetHours: (targets?['sleepTargetHours'] as num?)?.toDouble(),
    );
  }

  final double? startWeightKg;
  final double? targetWeightKg;
  final int? flowBaseline;
  final double? sleepTargetHours;
}

class ProgressRecords {
  const ProgressRecords({
    required this.weights,
    required this.sessions,
    required this.habitDays,
    required this.storedFlow,
    required this.nutrition,
    required this.state,
    required this.goals,
    this.healthDays = const [],
    this.restDays = const {},
    this.memberSince,
  });

  static const empty = ProgressRecords(
    weights: [],
    sessions: [],
    habitDays: [],
    storedFlow: [],
    nutrition: NutritionLogs.empty,
    state: ProgressState.empty,
    goals: ProgressGoals.empty,
  );

  final List<WeightLog> weights;
  final List<WorkoutSessionLog> sessions;
  final List<HabitDayLog> habitDays;
  final List<DailyFlowEntry> storedFlow;
  final NutritionLogs nutrition;
  final ProgressState state;
  final ProgressGoals goals;
  final List<HealthDayLog> healthDays;
  final Set<String> restDays;
  final DateTime? memberSince;
}

class ProgressService {
  ProgressService({
    NutritionLogService? nutritionLogService,
    HealthLogService? healthLogService,
    WorkoutProgramService? programService,
  }) {
    _nutritionLogService = nutritionLogService;
    _healthLogService = healthLogService;
    _programService = programService;
  }

  static const int historyDays = 180;
  static const int habitHistoryDays = 60;
  static const int nutritionHistoryDays = 60;
  static const int weightLogLimit = 200;
  static const int flowHistoryYears = 1;

  static DateTime flowHistoryStart(DateTime today) =>
      DateTime(today.year - flowHistoryYears, 1, 1);

  static const String _loggedAtField = 'loggedAt';
  static const String _completedAtField = 'completedAt';
  static const String _dateField = 'date';

  NutritionLogService? _nutritionLogService;
  HealthLogService? _healthLogService;
  WorkoutProgramService? _programService;

  NutritionLogService get _nutritionLogs =>
      _nutritionLogService ??= NutritionLogService();

  HealthLogService get _healthLogs => _healthLogService ??= HealthLogService();

  WorkoutProgramService get _programs =>
      _programService ??= WorkoutProgramService();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  DateTime? get _memberSince {
    try {
      return _auth.currentUser?.metadata.creationTime;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  String? get userId {
    try {
      return _auth.currentUser?.uid;
    } catch (e) {
      debugPrint('Firebase unavailable, skipping progress: $e');
      return null;
    }
  }

  String get _requireUserId {
    final uid = userId;
    if (uid == null) throw ProgressException('Please sign in again.');
    return uid;
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(AppCollection.users).doc(uid);

  CollectionReference<Map<String, dynamic>> _weightLogs(String uid) =>
      _userDoc(uid).collection(AppCollection.weightLogs);

  CollectionReference<Map<String, dynamic>> _sessions(String uid) =>
      _userDoc(uid).collection(AppCollection.workoutSessions);

  CollectionReference<Map<String, dynamic>> _habitLogs(String uid) =>
      _userDoc(uid).collection(AppCollection.habitLogs);

  CollectionReference<Map<String, dynamic>> _dailyFlow(String uid) =>
      _userDoc(uid).collection(AppCollection.dailyFlow);

  DocumentReference<Map<String, dynamic>> _stateDoc(String uid) => _userDoc(
    uid,
  ).collection(AppCollection.progress).doc(AppCollection.progressState);

  DocumentReference<Map<String, dynamic>> _onboardingDoc(String uid) =>
      _firestore.collection(AppCollection.onboardingDetails).doc(uid);

  Stream<ProgressRecords> watchRecords() {
    final uid = userId;
    if (uid == null) return Stream.value(ProgressRecords.empty);

    final now = DateTime.now();
    final historyStart = AppDateUtils.addDays(
      AppDateUtils.dateOnly(now),
      -historyDays,
    );
    final habitStart = AppDateUtils.addDays(
      AppDateUtils.dateOnly(now),
      -habitHistoryDays,
    );
    final nutritionStart = AppDateUtils.addDays(
      AppDateUtils.dateOnly(now),
      -nutritionHistoryDays,
    );
    final nutritionEnd = AppDateUtils.addDays(AppDateUtils.dateOnly(now), 1);

    return combineLatest([
      _weightStream(uid),
      _sessionStream(uid, historyStart),
      _habitStream(uid, habitStart),
      _flowStream(uid, flowHistoryStart(now)),
      _nutritionLogs.watchLogs(nutritionStart, nutritionEnd).handleError((
        Object error,
      ) {
        debugPrint('Progress nutrition logs unavailable: $error');
      }),
      _stateStream(uid),
      _goalsStream(uid),
      _healthLogs.watchDays(habitStart).handleError((Object error) {
        debugPrint('Progress health logs unavailable: $error');
      }),
      _programs.watchRestDays(habitStart, now).handleError((Object error) {
        debugPrint('Progress rest days unavailable: $error');
      }),
    ]).map(
      (values) => ProgressRecords(
        weights: values[0]! as List<WeightLog>,
        sessions: values[1]! as List<WorkoutSessionLog>,
        habitDays: values[2]! as List<HabitDayLog>,
        storedFlow: values[3]! as List<DailyFlowEntry>,
        nutrition: values[4]! as NutritionLogs,
        state: values[5]! as ProgressState,
        goals: values[6]! as ProgressGoals,
        healthDays: values[7]! as List<HealthDayLog>,
        restDays: values[8]! as Set<String>,
        memberSince: _memberSince,
      ),
    );
  }

  Stream<List<WeightLog>> _weightStream(String uid) => dayBoundedStream(
    (end) => _weightLogs(uid)
        .where(_loggedAtField, isLessThan: AppDateUtils.isoKey(end))
        .orderBy(_loggedAtField)
        .limitToLast(weightLogLimit)
        .snapshots()
        .map((snapshot) => _parse(snapshot, WeightLog.fromJson)),
  );

  Stream<List<WorkoutSessionLog>> _sessionStream(String uid, DateTime from) =>
      dayBoundedStream(
        (end) => _sessions(uid)
            .where(
              _completedAtField,
              isGreaterThanOrEqualTo: AppDateUtils.isoKey(from),
              isLessThan: AppDateUtils.isoKey(end),
            )
            .orderBy(_completedAtField)
            .snapshots()
            .map((snapshot) => _parse(snapshot, WorkoutSessionLog.fromJson)),
      );

  Stream<List<HabitDayLog>> _habitStream(String uid, DateTime from) =>
      dayBoundedStream(
        (end) => _habitLogs(uid)
            .where(
              _dateField,
              isGreaterThanOrEqualTo: AppDateUtils.dateKey(from),
              isLessThan: AppDateUtils.dateKey(end),
            )
            .orderBy(_dateField)
            .snapshots()
            .map((snapshot) => _parse(snapshot, HabitDayLog.fromJson)),
      );

  Stream<List<DailyFlowEntry>> watchDailyFlow(DateTime from) {
    final uid = userId;
    if (uid == null) return Stream.value(const []);
    return _flowStream(uid, from);
  }

  Stream<List<DailyFlowEntry>> _flowStream(String uid, DateTime from) =>
      dayBoundedStream(
        (end) => _dailyFlow(uid)
            .where(
              _dateField,
              isGreaterThanOrEqualTo: AppDateUtils.dateKey(from),
              isLessThan: AppDateUtils.dateKey(end),
            )
            .orderBy(_dateField)
            .snapshots()
            .map((snapshot) => _parse(snapshot, DailyFlowEntry.fromJson)),
      );

  Stream<ProgressState> _stateStream(String uid) =>
      _stateDoc(uid).snapshots().map((document) {
        final data = document.data();
        return data == null
            ? ProgressState.empty
            : ProgressState.fromJson(data);
      });

  Stream<ProgressGoals> _goalsStream(String uid) =>
      _onboardingDoc(uid).snapshots().map((document) {
        final data = document.data();
        return data == null
            ? ProgressGoals.empty
            : ProgressGoals.fromJson(data);
      });

  Future<String> addWeightLog(double weightKg, DateTime loggedAt) async {
    final uid = _requireUserId;
    final document = _weightLogs(uid).doc();
    final log = WeightLog(
      id: document.id,
      weightKg: weightKg,
      loggedAt: loggedAt,
    );
    await _write(
      'addWeightLog',
      'Could not save your weight. Please try again.',
      () => document.set(log.toJson()),
    );
    return document.id;
  }

  Future<void> deleteWeightLog(String id) async {
    final uid = _requireUserId;
    await _write(
      'deleteWeightLog',
      'Could not remove this weigh-in. Please try again.',
      () => _weightLogs(uid).doc(id).delete(),
    );
  }

  Future<void> saveState(ProgressState state) async {
    final uid = userId;
    if (uid == null) return;
    try {
      await _stateDoc(uid).set(state.toJson());
    } catch (e, stackTrace) {
      debugPrint('saveState failed: $e\n$stackTrace');
    }
  }

  Future<void> _write(
    String operation,
    String failureMessage,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on ProgressException {
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('$operation failed: $e\n$stackTrace');
      throw ProgressException(failureMessage);
    }
  }

  static List<T> _parse<T>(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    T Function(Map<String, dynamic> json) parse,
  ) {
    final items = <T>[];
    for (final document in snapshot.docs) {
      try {
        items.add(parse(document.data()));
      } catch (e) {
        debugPrint('Skipped unreadable progress document ${document.id}: $e');
      }
    }
    return items;
  }
}
