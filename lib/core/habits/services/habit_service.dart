import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/habit_day_log_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/streams/combine_latest.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/models/habit_draft.dart';
import 'package:floww/core/habits/models/habit_reminder_setting.dart';
import 'package:floww/core/habits/models/habit_suggestion.dart';
import 'package:floww/core/habits/services/habit_catalog_data.dart';
import 'package:floww/core/habits/services/habit_log_service.dart';

class HabitException implements Exception {
  HabitException(this.message);

  final String message;

  @override
  String toString() => message;
}

class HabitRecords {
  const HabitRecords({required this.habits, required this.days});

  static const empty = HabitRecords(habits: [], days: []);

  final List<HabitDefinition> habits;
  final List<HabitDayLog> days;
}

class HabitService {
  HabitService({HabitLogService? logService})
    : _logService = logService ?? HabitLogService();

  static const int historyDays = 370;
  static const String signedOutMessage = 'Please sign in again.';

  static const String _sortOrderField = 'sortOrder';

  final HabitLogService _logService;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  String? get userId {
    try {
      return _auth.currentUser?.uid;
    } catch (e) {
      debugPrint('Firebase unavailable, skipping habits: $e');
      return null;
    }
  }

  DateTime? get accountCreatedAt {
    try {
      return _auth.currentUser?.metadata.creationTime;
    } catch (e) {
      debugPrint('Firebase unavailable, skipping account date: $e');
      return null;
    }
  }

  String get _requireUserId {
    final uid = userId;
    if (uid == null) throw HabitException(signedOutMessage);
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _habits(String uid) => _firestore
      .collection(AppCollection.users)
      .doc(uid)
      .collection(AppCollection.habits);

  List<HabitSuggestion> get suggestions => HabitCatalogData.suggestions;

  List<HabitSuggestionGroup> get suggestionGroups => HabitCatalogData.groups;

  Stream<String?> watchUserId() {
    try {
      return _auth.authStateChanges().map((user) => user?.uid);
    } catch (e) {
      debugPrint('Firebase unavailable, skipping habit user watch: $e');
      return Stream.value(null);
    }
  }

  Future<DateTime?> fetchFirstLogDate() => _logService.fetchFirstDay();

  Stream<HabitRecords> watchRecords({int days = historyDays}) {
    final uid = userId;
    if (uid == null) return Stream.value(HabitRecords.empty);

    final from = AppDateUtils.addDays(
      AppDateUtils.dateOnly(DateTime.now()),
      -days,
    );

    return combineLatest([_habitStream(uid), _logService.watchDays(from)]).map(
      (values) => HabitRecords(
        habits: values[0]! as List<HabitDefinition>,
        days: values[1]! as List<HabitDayLog>,
      ),
    );
  }

  Future<String> createHabit(HabitDraft draft, {String? id, String? about}) =>
      _guard(
        'createHabit',
        'Could not add this habit. Please try again.',
        () async {
          final uid = _requireUserId;
          final collection = _habits(uid);
          final document = id == null ? collection.doc() : collection.doc(id);
          final habit = HabitDefinition(
            id: document.id,
            title: draft.title,
            target: draft.target,
            metric: draft.metric,
            icon: draft.icon,
            color: draft.color,
            emoji: draft.emoji,
            schedule: draft.schedule,
            goalType: draft.goalType,
            source: draft.source,
            createdAt: AppDateUtils.dateOnly(DateTime.now()),
            sortOrder: DateTime.now().millisecondsSinceEpoch,
            reminder: draft.reminder,
            description: draft.description,
            about: about,
            quitDays: draft.quitDays,
            startDate: draft.startDate,
            endDate: draft.endDate,
          );
          await document.set(habit.toJson());
          return document.id;
        },
      );

  Future<void> addSuggestion(
    HabitSuggestion suggestion, {
    HabitReminderSetting reminder = const HabitReminderSetting.auto(),
  }) => createHabit(
    HabitDraft(
      title: suggestion.title,
      target: suggestion.target,
      metric: suggestion.metric,
      icon: suggestion.icon,
      goalType: suggestion.goalType,
      source: suggestion.source,
      reminder: reminder,
      description: suggestion.description,
    ),
    id: suggestion.id,
    about: suggestion.about,
  );

  Future<void> addMissing(List<HabitSuggestion> suggestions) =>
      _guard('addMissing', 'Could not add your starter habits.', () async {
        final uid = _requireUserId;
        final existing = await _habits(uid).get();
        final ids = {for (final doc in existing.docs) doc.id};
        for (final suggestion in suggestions) {
          if (ids.contains(suggestion.id)) continue;
          await addSuggestion(suggestion);
        }
      });

  Future<void> updateHabit(String id, HabitDraft draft) => _guard(
    'updateHabit',
    'Could not save your changes. Please try again.',
    () => _habits(_requireUserId).doc(id).update({
      'title': draft.title,
      'target': draft.target,
      'metric': draft.metric.name,
      'icon': draft.icon.name,
      'color': draft.color?.name,
      'emoji': draft.emoji,
      'schedule': draft.schedule.toJson(),
      'goalType': draft.goalType.name,
      'source': draft.source.name,
      'reminderTime': draft.reminder.toJson(),
      'description': draft.description,
      'quitDays': draft.quitDays,
      'startDate': HabitDefinition.isoOf(draft.startDate),
      'endDate': HabitDefinition.isoOf(draft.endDate),
    }),
  );

  Future<void> updateStepsGoal(double steps) =>
      _guard('updateStepsGoal', 'Could not update your steps habit.', () async {
        final document = _habits(
          _requireUserId,
        ).doc(HabitCatalogData.stepsHabitId);
        final data = (await document.get()).data();
        if (data == null) return;
        final changes = stepsGoalChanges(HabitDefinition.fromJson(data), steps);
        if (changes.isNotEmpty) await document.update(changes);
      });

  @visibleForTesting
  static Map<String, dynamic> stepsGoalChanges(
    HabitDefinition habit,
    double steps,
  ) {
    final follows =
        habit.source == HabitSource.steps &&
        habit.metric == HabitMetric.steps &&
        habit.goalType == HabitGoalType.build;
    if (!follows || steps <= 0 || habit.target == steps) return const {};
    return {
      'target': steps,
      if (habit.description == HabitCatalogData.stepsDescription(habit.target))
        'description': HabitCatalogData.stepsDescription(steps),
    };
  }

  Future<void> restoreHabit(HabitDefinition definition) => _guard(
    'restoreHabit',
    'Could not restore this habit. Please try again.',
    () => _habits(_requireUserId).doc(definition.id).set(definition.toJson()),
  );

  Future<void> deleteHabit(String id) => _guard(
    'deleteHabit',
    'Could not remove this habit. Please try again.',
    () => _habits(_requireUserId).doc(id).delete(),
  );

  Future<void> saveDay(
    DateTime date,
    List<Habit> habits, {
    Set<String>? changedIds,
  }) => _guard(
    'saveDay',
    'Could not save your habits. Please try again.',
    () => _logService.saveDay(date, habits, changedIds: changedIds),
  );

  Future<void> raiseDay(
    DateTime date,
    List<Habit> habits,
    Set<String> raisedIds,
  ) => _guard(
    'raiseDay',
    'Could not save your habits. Please try again.',
    () => _logService.raiseDay(date, habits, raisedIds),
  );

  Stream<List<HabitDefinition>> _habitStream(String uid) => _habits(uid)
      .orderBy(_sortOrderField)
      .snapshots()
      .map((snapshot) => _parseAll(snapshot.docs.map((doc) => doc.data())));

  List<HabitDefinition> _parseAll(Iterable<Map<String, dynamic>> documents) {
    final habits = <HabitDefinition>[];
    for (final json in documents) {
      try {
        habits.add(HabitDefinition.fromJson(json));
      } catch (e) {
        debugPrint('Skipped unreadable habit ${json['id']}: $e');
      }
    }
    return habits;
  }

  Future<T> _guard<T>(
    String operation,
    String failureMessage,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on HabitException {
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('$operation failed: $e\n$stackTrace');
      throw HabitException(failureMessage);
    }
  }
}
