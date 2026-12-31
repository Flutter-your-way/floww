import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_collection.dart';
import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:floww/core/calisthenics/models/cal_week_progress.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_course_service.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/calisthenics/services/calisthenics_progression.dart';
import 'package:floww/core/calisthenics/services/calisthenics_weeks.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_screening.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/services/gym_plan_mapper.dart';
import 'package:floww/core/gym/services/gym_profile_builder.dart';
import 'package:floww/core/gym/services/gym_profile_service.dart';
import 'package:floww/core/gym/services/gym_progression.dart';
import 'package:floww/core/gym/services/gym_weeks.dart';
import 'package:floww/core/workout/models/program_phase.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/calisthenics/models/cal_entry_key.dart';
import 'package:floww/core/calisthenics/services/calisthenics_key_days.dart';
import 'package:floww/core/workout/models/key_slot.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/workout/services/secondary_session_builder.dart';
import 'package:floww/core/workout/services/key_session_planner.dart';
import 'package:floww/core/workout/services/training_rules.dart';
import 'package:floww/core/training_content/services/training_content.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';
import 'package:floww/core/workout/models/start_dose.dart';
import 'package:floww/core/workout/services/session_dose.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/workout/services/workout_progression.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';
import 'package:floww/core/yoga/data/yoga_module_data.dart';
import 'package:floww/core/yoga/models/yoga_profile.dart';
import 'package:floww/core/yoga/services/yoga_class_builder.dart';
import 'package:floww/core/yoga/services/yoga_course_service.dart';
import 'package:floww/core/yoga/services/yoga_plan_mapper.dart';

typedef _StartedDay = ({
  WorkoutPlanEntity? kept,
  WorkoutPlanEntity? finished,
  bool hasSession,
});

typedef _DayDoc = QueryDocumentSnapshot<Map<String, dynamic>>;

typedef _PlanProfiles = ({
  YogaProfile? yoga,
  CalisthenicsProfile? calisthenics,
  GymProfile? gym,
  StartDose dose,
});

class WorkoutPlanService extends WorkoutFirestore {
  WorkoutPlanService(
    this._catalogService, {
    YogaCourseService? yogaService,
    CalisthenicsCourseService? calisthenicsService,
    GymProfileService? gymService,
    Future<StartDose> Function()? startDoseLoader,
  }) : _yogaService = yogaService ?? YogaCourseService(),
       _calisthenicsService =
           calisthenicsService ?? CalisthenicsCourseService(),
       _gymService = gymService ?? GymProfileService(),
       _startDoseLoader = startDoseLoader ?? _loadStartDose;

  final Future<StartDose> Function() _startDoseLoader;
  Future<StartDose>? _startDose;

  static Future<StartDose> _loadStartDose() async {
    try {
      return StartDose.fromAnswers(
        await OnboardingAnswersService().loadAnswers(),
      );
    } catch (error) {
      debugPrint('loadStartDose failed: $error');
      return StartDose.none;
    }
  }

  Future<StartDose> _doseOf() => _startDose ??= _startDoseLoader();

  static const String _loadFailure = 'Could not load your planned workout.';
  static const String _saveFailure =
      'Could not update this workout. Please try again.';
  static const int _scheduleAheadDays = 28;
  static const String restField = 'isRest';
  static const String _idField = 'id';
  static const String _movedToField = 'movedTo';
  static const String _sessionField = 'sessionId';
  static const String _skippedField = 'isSkipped';
  static const int _maxInsightReasons = 3;
  static const int _maxAlternatives = 8;
  static const double _sameGroupBonus = 0.5;
  static const double _savedBonus = 0.25;
  static const double _defaultWeightStepKg = 2.5;

  final WorkoutCatalogService _catalogService;
  final YogaCourseService _yogaService;
  final CalisthenicsCourseService _calisthenicsService;
  final GymProfileService _gymService;

  CollectionReference<Map<String, dynamic>> _plans(String uid) =>
      collectionOf(uid, AppCollection.workoutPlans);

  Stream<List<WorkoutPlanEntity>> watchCatchUps(DateTime date) {
    final uid = userId;
    if (uid == null) return Stream.value(const []);
    return _plans(uid)
        .where(
          WorkoutPlanEntity.rescheduledToField,
          isEqualTo: AppDateUtils.dateKey(date),
        )
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              if (_storedPlanOf(doc.data()) case final plan?)
                if (!AppDateUtils.isSameDay(plan.date, date)) plan,
          ]..sort((a, b) => a.date.compareTo(b.date)),
        );
  }

  Future<void> scheduleCatchUp(WorkoutPlanEntity missed, DateTime day) async {
    final uid = requireUserId;
    await guard(
      'scheduleCatchUp',
      _saveFailure,
      () => _plans(uid).doc(AppDateUtils.dateKey(missed.date)).set({
        WorkoutPlanEntity.rescheduledToField: AppDateUtils.dateKey(day),
      }, SetOptions(merge: true)),
    );
  }

  Future<void> unscheduleCatchUp(WorkoutPlanEntity missed) async {
    final uid = requireUserId;
    await guard(
      'unscheduleCatchUp',
      _saveFailure,
      () => _plans(uid).doc(AppDateUtils.dateKey(missed.date)).set({
        WorkoutPlanEntity.rescheduledToField: FieldValue.delete(),
      }, SetOptions(merge: true)),
    );
  }

  Stream<WorkoutPlanEntity?> watchPlan(DateTime date) {
    final uid = userId;
    if (uid == null) return Stream.value(null);
    return _plans(uid).doc(AppDateUtils.dateKey(date)).snapshots().map((
      document,
    ) {
      return _storedPlanOf(document.data());
    });
  }

  static WorkoutPlanEntity? _storedPlanOf(Map<String, dynamic>? data) {
    if (data == null || data[restField] == true) return null;
    return WorkoutPlanEntity.fromJson(data);
  }

  Future<Map<String, dynamic>?> _documentOf(DateTime date) async {
    final uid = userId;
    if (uid == null) return null;
    return guard('loadPlan', _loadFailure, () async {
      final document = await _plans(uid).doc(AppDateUtils.dateKey(date)).get();
      return document.data();
    });
  }

  Future<WorkoutPlanEntity?> loadPlan(DateTime date) async =>
      _storedPlanOf(await _documentOf(date));

  Future<WorkoutPlanEntity?> nextPlanAfter(DateTime date) async {
    final uid = userId;
    if (uid == null) return null;
    return guard('nextPlanAfter', _loadFailure, () async {
      final snapshot = await _plans(uid)
          .orderBy(FieldPath.documentId)
          .startAfter([AppDateUtils.dateKey(date)])
          .limit(DateTime.daysPerWeek)
          .get();
      for (final doc in snapshot.docs) {
        final plan = _storedPlanOf(doc.data());
        if (plan != null) return plan;
      }
      return null;
    });
  }

  Future<List<WorkoutPlanEntity>> loadScheduleBetween(
    DateTime start,
    DateTime end, {
    required ActiveProgramEntry? activeProgram,
  }) async {
    final uid = userId;
    if (uid == null) return const [];
    final stored = await guard('loadSchedule', _loadFailure, () async {
      final snapshot = await _plans(uid)
          .orderBy(FieldPath.documentId)
          .startAt([AppDateUtils.dateKey(start)])
          .endBefore([AppDateUtils.dateKey(end)])
          .get();
      return {for (final doc in snapshot.docs) doc.id: doc.data()};
    });

    final program = activeProgram == null
        ? null
        : await _catalogService.programById(activeProgram.id);
    final catalog = program == null
        ? const <String, ExerciseCatalogEntry>{}
        : await _catalogMap();
    final programStart = activeProgram == null
        ? null
        : AppDateUtils.dateOnly(activeProgram.startedAt);
    final yoga = await _yogaProfileOf(program);
    final calisthenics = await _calisthenicsProfileOf(program);
    final gym = await _gymProfileOf(program);
    final dose = await _doseOf();

    final plans = <WorkoutPlanEntity>[];
    for (
      var date = AppDateUtils.dateOnly(start);
      date.isBefore(end);
      date = AppDateUtils.addDays(date, 1)
    ) {
      final document = stored[AppDateUtils.dateKey(date)];
      if (document != null) {
        final plan = document[_idField] == null
            ? null
            : _storedPlanOf(document);
        if (plan != null) plans.add(plan);
        continue;
      }
      if (program == null ||
          activeProgram == null ||
          programStart == null ||
          date.isBefore(programStart)) {
        continue;
      }
      final plan = _planOf(
        date: date,
        program: program,
        activeProgram: activeProgram,
        catalog: catalog,
        yoga: yoga,
        calisthenics: calisthenics,
        gym: gym,
        dose: dose,
      );
      if (plan != null) plans.add(plan);
    }
    return plans;
  }

  Future<void> savePlan(WorkoutPlanEntity plan) async {
    final uid = requireUserId;
    await guard('savePlan', _saveFailure, () {
      final batch = firestore.batch();
      batch.set(
        _plans(uid).doc(AppDateUtils.dateKey(plan.date)),
        plan.toJson(),
      );
      _catalogService.unlockInto(batch, uid, [
        for (final entry in plan.exercises) entry.exerciseId,
      ]);
      return batch.commit();
    });
  }

  Future<void> linkSession(DateTime date, String sessionId) async {
    final uid = requireUserId;
    await guard(
      'linkSession',
      _saveFailure,
      () => _plans(uid).doc(AppDateUtils.dateKey(date)).set({
        _sessionField: sessionId,
      }, SetOptions(merge: true)),
    );
  }

  Future<void> unlinkSession(DateTime date) async {
    final uid = requireUserId;
    await guard(
      'unlinkSession',
      _saveFailure,
      () => _plans(uid).doc(AppDateUtils.dateKey(date)).set({
        _sessionField: FieldValue.delete(),
      }, SetOptions(merge: true)),
    );
  }

  Future<WorkoutPlanEntity?> ensurePlanFor(
    DateTime date, {
    required ActiveProgramEntry? activeProgram,
  }) async {
    final document = await _documentOf(date);
    if (document != null) {
      final stored = _storedPlanOf(document);
      if (stored == null ||
          activeProgram == null ||
          stored.sessionId != null ||
          !_isLegacyCalisthenics(stored)) {
        return stored;
      }
    }
    if (activeProgram == null) return null;

    final program = await _catalogService.programById(activeProgram.id);
    if (program == null) return null;

    final plan = await buildPlan(
      date: date,
      program: program,
      activeProgram: activeProgram,
    );
    if (plan == null) return null;
    final latest = await _documentOf(date);
    if ((latest == null) != (document == null) ||
        latest?['programId'] != document?['programId']) {
      return _storedPlanOf(latest);
    }
    final marked = plan.marked();
    await savePlan(marked);
    return marked;
  }

  Future<WorkoutPlanEntity?> secondaryPlanFor(
    DateTime date, {
    required Map<String, dynamic> answers,
  }) async {
    final type = SecondarySessionBuilder.typeOf(answers);
    final primary = OnboardingData.primaryTypeOf(answers);
    if (type == null || primary == null) return null;
    return SecondarySessionBuilder.planOf(
      type: type,
      primary: primary,
      date: date,
      catalog: await _catalogMap(),
    );
  }

  Future<void> rebuildPlanFor(
    DateTime date, {
    required ActiveProgramEntry activeProgram,
  }) async {
    final stored = await loadPlan(date);
    if (stored == null || stored.sessionId != null) return;
    final program = await _catalogService.programById(activeProgram.id);
    if (program == null) return;
    final plan = await buildPlan(
      date: date,
      program: program,
      activeProgram: activeProgram,
    );
    if (plan != null) await savePlan(plan.marked());
  }

  Future<bool> refreshForContent() async {
    final uid = userId;
    if (uid == null) return false;
    return guard('refreshForContent', _saveFailure, () async {
      final state = WorkoutStateEntity.fromJson(
        (await stateDoc(uid).get()).data() ?? const {},
      );
      final active = state.activeProgram;
      if (active == null || active.id == state.generatedProgramId) return false;
      final program = await _catalogService.programById(active.id);
      if (program == null || program.isGenerated || program.isCustom) {
        return false;
      }
      final stamp = '${program.id}|${_stampOf(program)}';
      if (state.contentStamp == stamp) return false;
      if (state.contentStamp == null && TrainingContent.current.isEmpty) {
        return false;
      }
      final batch = firestore.batch();
      final changed = await _refreshInto(batch, uid, program, active);
      batch.set(stateDoc(uid), {
        WorkoutStateEntity.contentStampField: stamp,
      }, SetOptions(merge: true));
      await batch.commit();
      return changed;
    });
  }

  static String _stampOf(WorkoutProgramEntity program) =>
      TrainingContent.stampOf(
        YogaPlanMapper.isYoga(program.course)
            ? TrainingContent.yoga
            : CalisthenicsPlanMapper.isCourse(program.course)
            ? TrainingContent.calisthenics
            : TrainingContent.gym,
      );

  Future<bool> _refreshInto(
    WriteBatch batch,
    String uid,
    WorkoutProgramEntity program,
    ActiveProgramEntry active,
  ) async {
    final start = AppDateUtils.dateOnly(DateTime.now());
    final snapshot = await _plans(uid).orderBy(FieldPath.documentId).startAt([
      AppDateUtils.dateKey(start),
    ]).get();
    if (snapshot.docs.isEmpty) return false;
    final stored = {for (final doc in snapshot.docs) doc.id: doc.data()};
    final end = DateTime.parse(snapshot.docs.last.id);
    final catalog = await _catalogMap();
    final yoga = await _yogaProfileOf(program);
    final calisthenics = await _calisthenicsProfileOf(program);
    final gym = await _gymProfileOf(program);
    final dose = await _doseOf();
    WorkoutPlanEntity? build(DateTime date, WorkoutProgramEntity source) =>
        _planOf(
          date: date,
          program: source,
          activeProgram: active,
          catalog: catalog,
          yoga: yoga,
          calisthenics: calisthenics,
          gym: gym,
          dose: dose,
        );
    final bundled = TrainingContent.asBundled(
      () => WorkoutCatalogData.programOf(program.id),
    );
    bool isUntouched(WorkoutPlanEntity plan) {
      if (plan.contentMark != null) return plan.isAsBuilt;
      if (bundled == null) return false;
      final original = TrainingContent.asBundled(
        () => build(plan.date, bundled),
      );
      return original != null && original.hasSameWork(plan);
    }

    final unlocked = <String>{};
    var changed = false;
    for (
      var date = start;
      !date.isAfter(end);
      date = AppDateUtils.addDays(date, 1)
    ) {
      final key = AppDateUtils.dateKey(date);
      final document = stored[key];
      if (document != null) {
        final plan = document[_idField] == null
            ? null
            : _storedPlanOf(document);
        if (plan == null ||
            plan.sessionId != null ||
            plan.programId != program.id ||
            plan.rescheduledTo != null ||
            plan.carriedFrom != null ||
            !isUntouched(plan)) {
          continue;
        }
      }
      final fresh = build(date, program)?.marked();
      if (fresh == null) {
        if (document == null) continue;
        batch.delete(_plans(uid).doc(key));
      } else {
        final json = fresh.toJson();
        if (document != null &&
            jsonEncode(WorkoutPlanEntity.fromJson(document).toJson()) ==
                jsonEncode(json)) {
          continue;
        }
        batch.set(_plans(uid).doc(key), json);
        unlocked.addAll(fresh.exercises.map((entry) => entry.exerciseId));
      }
      changed = true;
    }
    _catalogService.unlockInto(batch, uid, [
      for (final id in unlocked)
        if (catalog[id]?.isAvailable == false) id,
    ]);
    return changed;
  }

  static final RegExp _legacyCalisthenicsEntry = RegExp(r'^cal\d-');

  bool _isLegacyCalisthenics(WorkoutPlanEntity plan) => plan.exercises.any(
    (entry) => _legacyCalisthenicsEntry.hasMatch(entry.id),
  );

  Future<List<ProgramDayEntry>> currentDaysOf(
    WorkoutProgramEntity program,
    ActiveProgramEntry activeProgram,
  ) async {
    final days = [
      for (final (index, day) in program.days.indexed)
        activeProgram.weekdays.length == program.days.length
            ? day.copyWith(weekday: activeProgram.weekdays[index])
            : day,
    ];
    if (program.course == null) return days;
    final catalog = await _catalogMap();
    final profiles = await _profilesOf(program, null);
    final today = AppDateUtils.dateOnly(DateTime.now());
    final from = today.isBefore(activeProgram.startDate)
        ? activeProgram.startDate
        : today;
    var fallback = const <ProgramDayEntry>[];
    for (
      var start = 0;
      start < _scheduleAheadDays;
      start += DateTime.daysPerWeek
    ) {
      final plans = [
        for (var offset = 0; offset < DateTime.daysPerWeek; offset++)
          ?_planOf(
            date: AppDateUtils.addDays(from, start + offset),
            program: program,
            activeProgram: activeProgram,
            catalog: catalog,
            yoga: profiles.yoga,
            calisthenics: profiles.calisthenics,
            gym: profiles.gym,
            dose: profiles.dose,
          ),
      ];
      if (plans.isEmpty) continue;
      final week = [
        for (final plan in plans)
          _editableDayOf(plan, activeProgram.programDateOf(plan.date).weekday),
      ]..sort((a, b) => a.weekday.compareTo(b.weekday));
      final isRegular = !plans.any(
        (plan) => _isLighterWeek(plan, program, activeProgram, profiles),
      );
      if (isRegular && week.length >= program.days.length) return week;
      if (week.length > fallback.length) fallback = week;
    }
    return fallback.isEmpty ? days : fallback;
  }

  bool _isLighterWeek(
    WorkoutPlanEntity plan,
    WorkoutProgramEntity program,
    ActiveProgramEntry activeProgram,
    _PlanProfiles profiles,
  ) {
    if (plan.isDeload) return true;
    final calisthenics = profiles.calisthenics;
    final week = calisthenics == null
        ? GymPlanMapper.sessionWeekOfPlan(plan)
        : CalisthenicsPlanMapper.sessionWeekOfPlan(
            plan,
            program,
            activeProgram,
            calisthenics,
          );
    return week != null && (week.isDeload || week.isTest);
  }

  ProgramDayEntry _editableDayOf(WorkoutPlanEntity plan, int weekday) {
    final isClass = YogaPlanMapper.isClassPlan(plan);
    return ProgramDayEntry(
      weekday: weekday,
      name: plan.name,
      focus: plan.focus,
      goal: plan.goal,
      durationMinutes: plan.durationMinutes,
      exercises: [
        for (final entry in plan.exercises)
          ProgramExerciseEntry(
            exerciseId: entry.exerciseId,
            section: entry.section,
            sets: entry.targetSets,
            reps: entry.targetReps,
            restSeconds: entry.restSeconds,
            repsInReserve: entry.repsInReserve,
            weightKg: entry.targetWeightKg,
            isFixed: true,
            entryId: isClass ? entry.id : null,
            name: entry.name,
            isTimed: entry.trackingMode == TrackingMode.duration,
          ),
      ],
    );
  }

  Future<void> scheduleProgram(
    WorkoutProgramEntity program,
    ActiveProgramEntry activeProgram, {
    DateTime? from,
    bool saveActive = false,
  }) async {
    final uid = requireUserId;
    final start = AppDateUtils.dateOnly(from ?? DateTime.now());

    await guard('scheduleProgram', _saveFailure, () async {
      final batch = firestore.batch();
      await _scheduleInto(batch, uid, program, activeProgram, start);
      if (saveActive) _setActive(batch, uid, activeProgram);
      await batch.commit();
    });
  }

  Future<_PlanProfiles> _profilesOf(
    WorkoutProgramEntity program,
    Map<String, dynamic>? answers,
  ) async {
    if (answers == null) {
      return (
        yoga: await _yogaProfileOf(program),
        calisthenics: await _calisthenicsProfileOf(program),
        gym: await _gymProfileOf(program),
        dose: await _doseOf(),
      );
    }
    return (
      yoga: YogaPlanMapper.isCourse(program.course)
          ? YogaCourseService.profileOf(answers)
          : null,
      calisthenics: CalisthenicsPlanMapper.isCourse(program.course)
          ? CalisthenicsCourseService.profileOf(
              answers,
            ).copyWith(state: await _calisthenicsService.stateService.load())
          : null,
      gym: GymPlanMapper.isCourse(program.course)
          ? await gymProfileFor(answers)
          : null,
      dose: StartDose.fromAnswers(answers),
    );
  }

  Future<GymProfile> gymProfileFor(Map<String, dynamic> answers) async =>
      GymProfileService.merge(
        GymProfileBuilder.profileOf(answers),
        await _gymService.loadRecord(),
      );

  Future<List<WorkoutPlanEntity>> previewPlans({
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required Map<String, dynamic> answers,
    required DateTime start,
    required int days,
    List<ExerciseCatalogEntry> newExercises = const [],
  }) async {
    final catalog = {...await _catalogMap(), ..._byId(newExercises)};
    final profiles = await _profilesOf(program, answers);
    final kept = (await _startedOn(start)).kept;
    return [
      for (var offset = 0; offset < days; offset++)
        ?offset == 0 && kept != null
            ? kept
            : _planOf(
                date: AppDateUtils.addDays(start, offset),
                program: program,
                activeProgram: activeProgram,
                catalog: catalog,
                yoga: profiles.yoga,
                calisthenics: profiles.calisthenics,
                gym: profiles.gym,
                dose: profiles.dose,
              ),
    ];
  }

  CollectionReference<Map<String, dynamic>> _sessions(String uid) =>
      collectionOf(uid, AppCollection.workoutSessions);

  Future<_StartedDay> _startedOn(DateTime date) async {
    const none = (kept: null, finished: null, hasSession: false);
    final uid = userId;
    if (uid == null) return none;
    final plan = await loadPlan(date);
    final id = plan?.sessionId;
    if (id == null) return none;
    return guard('startedOn', _loadFailure, () async {
      final session = (await _sessions(uid).doc(id).get()).data();
      final isInProgress =
          session?['status'] == WorkoutSessionStatus.inProgress.name;
      return (
        kept: isInProgress ? plan : null,
        finished: isInProgress ? null : plan,
        hasSession: session != null,
      );
    });
  }

  Future<WorkoutPlanEntity?> applyProgram({
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required Map<String, dynamic>? answers,
    required DateTime from,
    Map<String, Map<String, dynamic>> details = const {},
    DateTime? clearFrom,
    bool savesProgram = true,
    WorkoutPlanEntity? finishedToday,
    List<ExerciseCatalogEntry> newExercises = const [],
  }) async {
    final uid = requireUserId;
    final today = AppDateUtils.dateKey(from);
    final started = await _startedOn(from);
    final finished = started.finished;
    await guard('applyProgram', _saveFailure, () async {
      final batch = firestore.batch();
      final upcoming = await _plans(uid).orderBy(FieldPath.documentId).startAt([
        AppDateUtils.dateKey(clearFrom ?? from),
      ]).get();
      for (final doc in upcoming.docs) {
        if (doc.data()[_sessionField] == null ||
            (finished != null && doc.id == today)) {
          batch.delete(doc.reference);
        }
      }
      if (finished != null && started.hasSession) {
        batch.set(_sessions(uid).doc(finished.sessionId), {
          WorkoutSessionEntity.sourceField: WorkoutSessionEntity.manualSource,
          WorkoutSessionEntity.replacedField: true,
        }, SetOptions(merge: true));
      }
      if (details.isNotEmpty) {
        batch.set(
          firestore.collection(AppCollection.onboardingDetails).doc(uid),
          details,
          SetOptions(merge: true),
        );
      }
      if (savesProgram) {
        batch.set(
          collectionOf(uid, AppCollection.workoutPrograms).doc(program.id),
          program.toJson(),
        );
      }
      if (program.isGenerated) {
        batch.set(stateDoc(uid), {
          'generatedProgramId': program.id,
        }, SetOptions(merge: true));
      }
      _catalogService.createInto(batch, uid, newExercises);
      await _scheduleInto(
        batch,
        uid,
        program,
        activeProgram,
        from,
        answers: answers,
        replacedDay: finished == null ? null : today,
        newExercises: newExercises,
      );
      if (finishedToday != null && started.kept == null) {
        await _relinkInto(batch, uid, finishedToday);
      }
      _setActive(batch, uid, activeProgram);
      await batch.commit();
      _startDose = null;
    });
    return finished;
  }

  Future<void> _relinkInto(
    WriteBatch batch,
    String uid,
    WorkoutPlanEntity finished,
  ) async {
    final session = _sessions(uid).doc(finished.sessionId);
    if (!(await session.get()).exists) return;
    batch.set(
      _plans(uid).doc(AppDateUtils.dateKey(finished.date)),
      finished.toJson(),
    );
    batch.set(session, {
      WorkoutSessionEntity.sourceField: FieldValue.delete(),
      WorkoutSessionEntity.replacedField: FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<void> _scheduleInto(
    WriteBatch batch,
    String uid,
    WorkoutProgramEntity program,
    ActiveProgramEntry activeProgram,
    DateTime start, {
    Map<String, dynamic>? answers,
    String? replacedDay,
    List<ExerciseCatalogEntry> newExercises = const [],
  }) async {
    final aheadDays = activeProgram.totalDays > _scheduleAheadDays
        ? activeProgram.totalDays
        : _scheduleAheadDays;
    final end = AppDateUtils.addDays(start, aheadDays);
    final catalog = {...await _catalogMap(), ..._byId(newExercises)};
    final existing = await _plans(uid)
        .orderBy(FieldPath.documentId)
        .startAt([AppDateUtils.dateKey(start)])
        .endBefore([AppDateUtils.dateKey(end)])
        .get();
    final started = {
      for (final doc in existing.docs)
        if (doc.data()[_sessionField] != null && doc.id != replacedDay) doc.id,
    };
    final profiles = await _profilesOf(program, answers);
    final scheduledIds = <String>{...program.exerciseIds};
    for (var offset = 0; offset < aheadDays; offset++) {
      final date = AppDateUtils.addDays(start, offset);
      final key = AppDateUtils.dateKey(date);
      if (started.contains(key)) continue;
      final plan = _planOf(
        date: date,
        program: program,
        activeProgram: activeProgram,
        catalog: catalog,
        yoga: profiles.yoga,
        calisthenics: profiles.calisthenics,
        gym: profiles.gym,
        dose: profiles.dose,
      );
      final document = _plans(uid).doc(key);
      if (plan == null) {
        batch.delete(document);
      } else {
        batch.set(document, plan.marked().toJson());
        scheduledIds.addAll(plan.exercises.map((entry) => entry.exerciseId));
      }
    }
    _catalogService.unlockInto(batch, uid, [
      for (final id in scheduledIds)
        if (catalog[id]?.isAvailable == false) id,
    ]);
  }

  void _setActive(WriteBatch batch, String uid, ActiveProgramEntry? active) =>
      batch.set(stateDoc(uid), {
        'activeProgram': active?.toJson(),
      }, SetOptions(merge: true));

  Future<void> clearUpcoming(DateTime from, {bool stopProgram = false}) async {
    final uid = requireUserId;
    await guard('clearUpcoming', _saveFailure, () async {
      final today = AppDateUtils.dateKey(from);
      final (upcoming, started) = await (
        _plans(uid).orderBy(FieldPath.documentId).startAt([today]).get(),
        stopProgram ? _sessionsOn(uid, today) : Future.value(const <_DayDoc>[]),
      ).wait;
      final inProgress = {
        for (final session in started)
          if (session.data()['status'] == WorkoutSessionStatus.inProgress.name)
            session.id,
      };
      final batch = firestore.batch();
      for (final doc in upcoming.docs) {
        final sessionId = doc.data()[_sessionField];
        final isFinishedToday =
            stopProgram && doc.id == today && !inProgress.contains(sessionId);
        if (sessionId == null || isFinishedToday) batch.delete(doc.reference);
      }
      for (final session in started) {
        if (!inProgress.contains(session.id)) _leaveBehind(batch, session);
      }
      if (stopProgram) _setActive(batch, uid, null);
      await batch.commit();
    });
  }

  Future<List<_DayDoc>> _sessionsOn(String uid, String day) async =>
      (await _sessions(uid).where('date', isEqualTo: day).get()).docs;

  void _leaveBehind(WriteBatch batch, _DayDoc session) {
    final data = session.data();
    if (data[WorkoutSessionEntity.sourceField] ==
        WorkoutSessionEntity.manualSource) {
      return;
    }
    batch.set(session.reference, {
      WorkoutSessionEntity.replacedField: true,
      if (data['planDate'] == null)
        WorkoutSessionEntity.sourceField: WorkoutSessionEntity.manualSource,
    }, SetOptions(merge: true));
  }

  Future<void> shiftToToday({
    required DateTime today,
    required ActiveProgramEntry shifted,
  }) async {
    final uid = requireUserId;
    final tomorrow = AppDateUtils.addDays(today, 1);
    final tomorrowKey = AppDateUtils.dateKey(tomorrow);
    final program = await _catalogService.programById(shifted.id);
    await guard('shiftToToday', _saveFailure, () async {
      final batch = firestore.batch();
      if (program != null) {
        await _scheduleInto(batch, uid, program, shifted, tomorrow);
      }
      _setActive(batch, uid, shifted);
      batch.set(_plans(uid).doc(AppDateUtils.dateKey(today)), {
        ..._restOf(today),
        _movedToField: tomorrowKey,
      });
      await batch.commit();
    });
  }

  Future<WorkoutPlanEntity?> postponedPlanOf(DateTime date) async {
    final document = await _documentOf(date);
    if (document == null ||
        document[restField] != true ||
        document[_skippedField] == true) {
      return null;
    }
    final movedTo = document[_movedToField];
    final target = movedTo is String
        ? DateTime.parse(movedTo)
        : AppDateUtils.addDays(date, 1);
    final plan = await loadPlan(target);
    if (plan == null || plan.sessionId != null) return null;
    return plan;
  }

  Future<void> restoreToToday({
    required DateTime today,
    required ActiveProgramEntry restored,
    required WorkoutPlanEntity postponed,
  }) async {
    final uid = requireUserId;
    final program = await _catalogService.programById(restored.id);
    await guard('restoreToToday', _saveFailure, () async {
      final batch = firestore.batch();
      if (program != null) {
        await _scheduleInto(
          batch,
          uid,
          program,
          restored,
          AppDateUtils.addDays(today, 1),
        );
      }
      _setActive(batch, uid, restored);
      batch.set(
        _plans(uid).doc(AppDateUtils.dateKey(today)),
        postponed
            .copyWith(date: AppDateUtils.dateOnly(today), isAdapted: false)
            .toJson(),
      );
      await batch.commit();
    });
  }

  Future<Map<String, Map<String, dynamic>?>> planDaysOf(
    List<DateTime> dates,
  ) async {
    final uid = requireUserId;
    return guard('planDaysOf', _loadFailure, () async {
      final days = <String, Map<String, dynamic>?>{};
      for (final date in dates) {
        final key = AppDateUtils.dateKey(date);
        days[key] = (await _plans(uid).doc(key).get()).data();
      }
      return days;
    });
  }

  Future<void> restorePlanDays(Map<String, Map<String, dynamic>?> days) async {
    final uid = requireUserId;
    await guard('restorePlanDays', _saveFailure, () {
      final batch = firestore.batch();
      for (final day in days.entries) {
        final document = _plans(uid).doc(day.key);
        final data = day.value;
        if (data == null) {
          batch.delete(document);
        } else {
          batch.set(document, data);
        }
      }
      return batch.commit();
    });
  }

  Future<void> skipDay(DateTime date) async {
    final uid = requireUserId;
    await guard(
      'skipDay',
      _saveFailure,
      () => _plans(uid).doc(AppDateUtils.dateKey(date)).set({
        ..._restOf(date),
        _skippedField: true,
      }),
    );
  }

  Future<void> movePlan(
    WorkoutPlanEntity plan,
    DateTime to, {
    WorkoutPlanEntity? swapWith,
  }) async {
    final uid = requireUserId;
    final from = AppDateUtils.dateOnly(plan.date);
    final target = AppDateUtils.dateOnly(to);
    await guard('movePlan', _saveFailure, () {
      final batch = firestore.batch();
      batch.set(
        _plans(uid).doc(AppDateUtils.dateKey(target)),
        plan.copyWith(date: target, isAdapted: false).toJson(),
      );
      batch.set(
        _plans(uid).doc(AppDateUtils.dateKey(from)),
        swapWith == null
            ? {..._restOf(from), _skippedField: true}
            : swapWith.copyWith(date: from, isAdapted: false).toJson(),
      );
      return batch.commit();
    });
  }

  Map<String, dynamic> _restOf(DateTime date) => {
    'date': AppDateUtils.dateKey(date),
    restField: true,
  };

  Future<WorkoutPlanEntity?> buildPlan({
    required DateTime date,
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
  }) async => _planOf(
    date: date,
    program: program,
    activeProgram: activeProgram,
    catalog: await _catalogMap(),
    yoga: await _yogaProfileOf(program),
    calisthenics: await _calisthenicsProfileOf(program),
    gym: await _gymProfileOf(program),
    dose: await _doseOf(),
  );

  Future<GymProfile?> _gymProfileOf(WorkoutProgramEntity? program) async =>
      GymPlanMapper.isCourse(program?.course)
      ? _gymService.loadProfile()
      : null;

  Future<YogaProfile?> _yogaProfileOf(WorkoutProgramEntity? program) async =>
      YogaPlanMapper.isYoga(program?.course)
      ? _yogaService.loadProfile()
      : null;

  Future<CalisthenicsProfile?> _calisthenicsProfileOf(
    WorkoutProgramEntity? program,
  ) async => CalisthenicsPlanMapper.isCourse(program?.course)
      ? _calisthenicsService.loadProfile()
      : null;

  Future<WorkoutPlanEntity?> preparePlanFor(
    DateTime date, {
    required ActiveProgramEntry? activeProgram,
    required List<WorkoutSessionEntity> history,
    required Future<WorkoutReadiness> Function() readiness,
    bool adaptive = true,
  }) async {
    final plan = await ensurePlanFor(date, activeProgram: activeProgram);
    if (plan == null || !adaptive) return plan;
    final isToday = AppDateUtils.isSameDay(date, DateTime.now());
    if (!isToday ||
        plan.isAdapted ||
        plan.sessionId != null ||
        plan.programId == null) {
      return plan;
    }
    final context = await readiness();
    final catalog = await _catalogMap();
    if (CalisthenicsPlanMapper.isPlan(plan)) {
      final profile = await _calisthenicsService.loadProfile();
      final base = await _passWeekPlan(
        plan,
        activeProgram: activeProgram,
        history: history,
        profile: profile,
        catalog: catalog,
      );
      final result = CalisthenicsProgression.adaptWithStages(
        base,
        history: history,
        catalog: catalog,
        profile: profile,
        readiness: context,
        weekProgress: await _calWeekProgressOf(
          activeProgram,
          history: history,
          profile: profile,
        ),
      );
      final program = activeProgram == null
          ? null
          : await _catalogService.programById(activeProgram.id);
      final week = program == null || activeProgram == null
          ? null
          : CalisthenicsPlanMapper.sessionWeekOfPlan(
              plan,
              program,
              activeProgram,
              profile,
            );
      final calProgram = program == null
          ? null
          : CalisthenicsPlanMapper.programOf(program);
      final keys = calProgram == null || activeProgram == null
          ? null
          : _CalendarKeys(
              slotOf: (date, entries) {
                final calWeek = CalisthenicsPlanMapper.weekOf(
                  calProgram,
                  activeProgram,
                  profile,
                  date,
                );
                final keyDays = CalisthenicsKeyDays.of(
                  calProgram,
                  profile,
                  calWeek,
                );
                final day = [
                  for (final entry in entries)
                    if (CalEntryKey.parse(entry.id) case final key?) key.day,
                ].firstOrNull;
                return CalisthenicsPlanMapper.keySlotOf(
                  date,
                  entries,
                  isKey: day != null && keyDays.contains(day),
                );
              },
              isEntries: CalisthenicsPlanMapper.isEntries,
            );
      final dosed = await _withKeySessions(
        dosedPlan(
          result.plan,
          context: context,
          catalog: catalog,
          rows: CalisthenicsPlanMapper.doseRowsOf(result.plan),
          week: week ?? SessionWeek(isDeload: plan.isDeload),
        ),
        base: base,
        context: context,
        keys: keys,
        activeProgram: activeProgram,
        history: history,
      );
      if (!dosed.isAdapted) {
        return preparePlanFor(
          date,
          activeProgram: activeProgram,
          history: history,
          readiness: readiness,
          adaptive: adaptive,
        );
      }
      final saved = await _saveAdapted(plan, dosed);
      if (result.stages.isNotEmpty) {
        try {
          await _calisthenicsService.stateService.recordStages(result.stages);
        } on WorkoutException catch (error) {
          debugPrint('recordCalisthenicsStages failed: $error');
        }
      }
      return saved;
    }
    if (GymPlanMapper.isPlan(plan)) {
      final stored = await _gymService.loadProfile();
      final repeatPain = GymScreening.repeatPainOf(history, DateTime.now())
        ..removeAll(stored.painJoints);
      final profile = repeatPain.isEmpty
          ? stored
          : stored.copyWith(painJoints: {...stored.painJoints, ...repeatPain});
      final passed = await _gymPassWeekPlan(
        plan,
        activeProgram: activeProgram,
        history: history,
        profile: profile,
        catalog: catalog,
      );
      final base = repeatPain.isEmpty || activeProgram == null
          ? passed
          : await _repeatPainPlan(
              passed,
              joints: repeatPain,
              activeProgram: activeProgram,
              profile: profile,
              catalog: catalog,
            );
      final adapted = GymProgression.adapt(
        base,
        history: history,
        profile: profile,
        calibrationDrop: TrainingRules.missedCalibration([
          for (final session in history)
            if (GymProgression.isCountable(session) &&
                GymPlanMapper.isEntries(session.exercises) &&
                (activeProgram == null ||
                    !session.startedAt.isBefore(activeProgram.startedAt)))
              session,
        ]),
      );
      final dosed = await _withKeySessions(
        dosedPlan(
          adapted,
          context: context,
          catalog: catalog,
          rows: GymPlanMapper.doseRowsOf(adapted),
          week:
              GymPlanMapper.sessionWeekOfPlan(adapted) ??
              SessionWeek(isDeload: plan.isDeload),
        ),
        base: base,
        context: context,
        keys: const _CalendarKeys(
          slotOf: GymPlanMapper.keySlotOf,
          isEntries: GymPlanMapper.isEntries,
        ),
        activeProgram: activeProgram,
        history: history,
      );
      if (!dosed.isAdapted) {
        return preparePlanFor(
          date,
          activeProgram: activeProgram,
          history: history,
          readiness: readiness,
          adaptive: adaptive,
        );
      }
      return _saveAdapted(plan, dosed);
    }
    final adapted = adaptPlan(
      plan,
      history: history,
      catalog: catalog,
      readiness: context,
    );
    final dosed = YogaPlanMapper.isClassPlan(plan)
        ? adapted
        : dosedPlan(
            adapted,
            context: context,
            catalog: catalog,
            rows: gymDoseRowsOf(adapted),
            week: SessionWeek(isDeload: plan.isDeload),
          );
    return _saveAdapted(plan, dosed);
  }

  Future<WorkoutPlanEntity> _saveAdapted(
    WorkoutPlanEntity plan,
    WorkoutPlanEntity adapted,
  ) async {
    final saved = plan.isAsBuilt ? adapted.marked() : adapted;
    await savePlan(saved);
    return saved;
  }

  Future<WorkoutPlanEntity> _withKeySessions(
    WorkoutPlanEntity dosed, {
    required WorkoutPlanEntity base,
    required WorkoutReadiness context,
    required _CalendarKeys? keys,
    required ActiveProgramEntry? activeProgram,
    required List<WorkoutSessionEntity> history,
  }) async {
    if (keys == null || activeProgram == null) return dosed;
    try {
      final date = AppDateUtils.dateOnly(dosed.date);
      final weekPlans = await loadScheduleBetween(
        AppDateUtils.startOfWeek(date),
        AppDateUtils.addDays(AppDateUtils.endOfWeek(date), 1),
        activeProgram: activeProgram,
      );
      bool doneOn(DateTime day) => history.any(
        (session) => session.fulfillsPlanOn(day) && session.isCompleted,
      );
      final slots = [
        for (final plan in weekPlans)
          if (keys.isPlan(plan)) (plan, keys.slotOf(plan.date, plan.exercises)),
      ];
      final missed = keys.slotOf(date, base.exercises);
      if (missed.isKey && (context.isRestore || context.trainingDone)) {
        final move = KeySessionPlanner.moveOf(
          missed: missed,
          upcoming: [
            for (final (plan, slot) in slots)
              if (plan.date.isAfter(date)) slot,
          ],
          done: [
            for (final session in history)
              if (session.isCompleted && keys.isEntries(session.exercises))
                keys.slotOf(session.date, session.exercises),
          ],
          carriedThisWeek: weekPlans.where((plan) => plan.isCarriedKey).length,
        );
        if (move == null) return dosed;
        await savePlan(
          base.copyWith(date: move.to, isAdapted: false, carriedFrom: date),
        );
        return dosed.copyWith(
          insight: '${dosed.insight}${KeySessionPlanner.moveNoteOf(move)}',
        );
      }
      final keyDone = [
        for (final (plan, slot) in slots)
          if (slot.isKey && plan.date.isBefore(date) && doneOn(plan.date)) plan,
      ].length;
      if (missed.isKey ||
          dosed.isCarriedKey ||
          !KeySessionPlanner.fridayBecomesKey(
            today: AppDateUtils.addDays(date, -1),
            keyDone: keyDone,
          )) {
        return dosed;
      }
      final owed = [
        for (final (plan, slot) in slots)
          if (slot.isKey && plan.date.isBefore(date) && !doneOn(plan.date))
            plan,
      ].firstOrNull;
      if (owed == null) return dosed;
      final program = await _catalogService.programById(activeProgram.id);
      final rebuilt = program == null
          ? null
          : await buildPlan(
              date: owed.date,
              program: program,
              activeProgram: activeProgram,
            );
      if (rebuilt == null) return dosed;
      final guarded = rebuilt.copyWith(
        date: date,
        isAdapted: false,
        carriedFrom: owed.date,
        insight:
            '${rebuilt.insight}\n\nOnly $keyDone of '
            '${KeySessionPlanner.weeklyKeyMinimum} key sessions were done by '
            'Thursday, so today is your key session, at the dose your State '
            'allows.',
      );
      await savePlan(guarded);
      return guarded;
    } on WorkoutException catch (error) {
      debugPrint('key session planning failed: $error');
      return dosed;
    }
  }

  Future<WorkoutPlanEntity> _repeatPainPlan(
    WorkoutPlanEntity plan, {
    required Set<GymJoint> joints,
    required ActiveProgramEntry activeProgram,
    required GymProfile profile,
    required Map<String, ExerciseCatalogEntry> catalog,
  }) async {
    final program = await _catalogService.programById(activeProgram.id);
    final rebuilt = program == null
        ? null
        : _planOf(
            date: plan.date,
            program: program,
            activeProgram: activeProgram,
            catalog: catalog,
            gym: profile,
            dose: await _doseOf(),
            calisthenicsWeek: GymWeeks.weekOfPlan(plan),
          );
    final source = rebuilt ?? plan;
    return source.copyWith(
      insight: [
        source.insight,
        for (final joint in joints)
          TrainingRules.repeatPainNoteOf(joint.answer),
      ].join('\n\n'),
    );
  }

  Future<CalWeekProgress> _calWeekProgressOf(
    ActiveProgramEntry? activeProgram, {
    required List<WorkoutSessionEntity> history,
    required CalisthenicsProfile profile,
  }) async {
    if (activeProgram == null) return CalWeekProgress.start;
    final program = await _catalogService.programById(activeProgram.id);
    final calProgram = program == null
        ? null
        : CalisthenicsPlanMapper.programOf(program);
    if (calProgram == null) return CalWeekProgress.start;
    final since = profile.state.programId == calProgram.id
        ? profile.state.startedOn
        : activeProgram.startedAt;
    final progress = CalisthenicsWeeks.isGated(calProgram)
        ? CalisthenicsWeeks.progressOf(calProgram, history, since: since)
        : CalWeekProgress.start;
    final sessions = CalisthenicsWeeks.sessionsOf(
      calProgram,
      history,
      since: since,
    );
    if (!TrainingRules.missedCalibration(sessions)) return progress;
    return CalWeekProgress(
      week: progress.week,
      repeats: progress.repeats,
      testFails: progress.testFails,
      regressSteps: progress.regressSteps + 1,
      note: TrainingRules.calibrationNote,
    );
  }

  Future<WorkoutPlanEntity> _passWeekPlan(
    WorkoutPlanEntity plan, {
    required ActiveProgramEntry? activeProgram,
    required List<WorkoutSessionEntity> history,
    required CalisthenicsProfile profile,
    required Map<String, ExerciseCatalogEntry> catalog,
  }) async {
    if (activeProgram == null) return plan;
    final program = await _catalogService.programById(activeProgram.id);
    if (program == null) return plan;
    final calProgram = CalisthenicsPlanMapper.programOf(program);
    if (calProgram == null) return plan;
    final calendarWeek = CalisthenicsPlanMapper.weekOf(
      calProgram,
      activeProgram,
      profile,
      plan.date,
    );
    final passWeek = CalisthenicsWeeks.weekOf(
      calProgram,
      history,
      since: profile.state.programId == calProgram.id
          ? profile.state.startedOn
          : activeProgram.startedAt,
    );
    if (passWeek >= calendarWeek) return plan;
    final rebuilt = _planOf(
      date: plan.date,
      program: program,
      activeProgram: activeProgram,
      catalog: catalog,
      calisthenics: profile,
      dose: await _doseOf(),
      calisthenicsWeek: passWeek,
    );
    if (rebuilt == null) return plan;
    return rebuilt.copyWith(
      insight:
          '${rebuilt.insight}\n\nProgram week $passWeek: weeks move on after '
          'a full pass through your training days, so missed days never skip '
          'ahead.',
    );
  }

  Future<WorkoutPlanEntity> _gymPassWeekPlan(
    WorkoutPlanEntity plan, {
    required ActiveProgramEntry? activeProgram,
    required List<WorkoutSessionEntity> history,
    required GymProfile profile,
    required Map<String, ExerciseCatalogEntry> catalog,
  }) async {
    if (activeProgram == null) return plan;
    final program = await _catalogService.programById(activeProgram.id);
    if (program == null) return plan;
    final gymProgram = GymPlanMapper.programOf(program);
    final week = GymPlanMapper.sessionWeekOfPlan(plan);
    if (gymProgram == null || week == null) return plan;
    final current = GymWeeks.weekOfPlan(plan);
    final passWeek = GymWeeks.weekOf(
      gymProgram,
      history,
      since: activeProgram.startedAt,
    );
    if (current == null || passWeek >= current) return plan;
    final rebuilt = _planOf(
      date: plan.date,
      program: program,
      activeProgram: activeProgram,
      catalog: catalog,
      gym: profile,
      dose: await _doseOf(),
      calisthenicsWeek: passWeek,
    );
    if (rebuilt == null) return plan;
    return rebuilt.copyWith(
      insight:
          '${rebuilt.insight}\n\nProgram week $passWeek: weeks move on after '
          'a full pass through your training days, so missed days never skip '
          'ahead.',
    );
  }

  static const Set<String> _legMuscles = {
    'Quadriceps',
    'Hamstrings',
    'Glutes',
    'Calves',
  };
  static const double _legShare = 0.5;
  static const int _genericMainLifts = 2;

  static Map<String, DoseRow> gymDoseRowsOf(WorkoutPlanEntity plan) {
    final rows = <String, DoseRow>{};
    var mainIndex = 0;
    for (final entry in plan.exercises) {
      if (entry.section != WorkoutSectionKind.main) continue;
      final legs = entry.muscleShares.entries.any(
        (share) => _legMuscles.contains(share.key) && share.value >= _legShare,
      );
      rows[entry.id] = DoseRow(
        isMainLift: mainIndex < _genericMainLifts,
        areas: {if (legs) ProtectedArea.legs},
      );
      mainIndex++;
    }
    return rows;
  }

  static WorkoutPlanEntity dosedPlan(
    WorkoutPlanEntity plan, {
    required WorkoutReadiness context,
    required Map<String, ExerciseCatalogEntry> catalog,
    required Map<String, DoseRow> rows,
    required SessionWeek week,
  }) {
    final result = SessionDose.apply(
      plan,
      context: context,
      rows: rows,
      week: week,
      zoneTwo: CalisthenicsPlanMapper.exerciseOf(
        CalisthenicsPlanMapper.zoneTwoId,
        catalog,
      ),
    );
    if (result.notes.isEmpty) return result.plan;
    return result.plan.copyWith(
      isAdapted: true,
      insight: '${result.plan.insight}\n\n${result.notes.join('\n')}',
    );
  }

  WorkoutPlanEntity adaptPlan(
    WorkoutPlanEntity plan, {
    required List<WorkoutSessionEntity> history,
    required Map<String, ExerciseCatalogEntry> catalog,
    required WorkoutReadiness readiness,
    CalisthenicsProfile? calisthenics,
  }) {
    if (YogaPlanMapper.isClassPlan(plan)) {
      return _adaptYogaPlan(plan, readiness);
    }
    if (GymPlanMapper.isPlan(plan)) {
      return GymProgression.adapt(
        plan,
        history: history,
        profile: GymProfile.standard,
      );
    }
    if (CalisthenicsPlanMapper.isPlan(plan)) {
      return CalisthenicsProgression.adapt(
        plan,
        history: history,
        catalog: catalog,
        profile: calisthenics ?? CalisthenicsProfile.standard,
        readiness: readiness,
      );
    }
    final reasons = <String>[];
    final exercises = <WorkoutEntryEntity>[];
    for (final entry in plan.exercises) {
      final exercise = catalog[entry.exerciseId];
      final suggestion = WorkoutProgression.suggest(
        planned: entry,
        history: WorkoutProgression.historyOf(history, entry.exerciseId),
        weightStepKg: exercise?.weightStepKg ?? _defaultWeightStepKg,
        isDeload: plan.isDeload,
      );
      final reason = suggestion.reason;
      if (reason != null && entry.section == WorkoutSectionKind.main) {
        reasons.add(reason);
      }
      final sets = suggestion.sets;
      exercises.add(
        entry.copyWith(
          targetSets: sets,
          targetReps: suggestion.reps,
          targetWeightKg: suggestion.weightKg,
        ),
      );
    }

    final notes = <String>[...reasons.take(_maxInsightReasons)];
    return plan.copyWith(
      exercises: exercises,
      isAdapted: true,
      insight: notes.isEmpty
          ? plan.insight
          : '${plan.insight}\n\n${notes.join('\n')}',
    );
  }

  WorkoutPlanEntity _adaptYogaPlan(
    WorkoutPlanEntity plan,
    WorkoutReadiness readiness,
  ) {
    if (!readiness.isLow) return plan.copyWith(isAdapted: true);
    return plan.copyWith(
      exercises: YogaPlanMapper.gentle(plan.exercises),
      isAdapted: true,
      insight:
          '${plan.insight}\n\nReadiness is low (${readiness.reasons.join(', ')}), '
          'so WAVE kept today gentle: no more than 2 Surya Namaskar rounds and '
          'shorter holds. Rest whenever you need.',
    );
  }

  static List<ExerciseCatalogEntry> alternativesOf(
    WorkoutEntryEntity entry,
    List<ExerciseCatalogEntry> catalog,
  ) {
    ExerciseCatalogEntry? current;
    for (final exercise in catalog) {
      if (exercise.id == entry.exerciseId) current = exercise;
    }
    final scored = <(ExerciseCatalogEntry, double)>[];
    for (final exercise in catalog) {
      if (exercise.id == entry.exerciseId) continue;
      var score = 0.0;
      for (final share in entry.muscleShares.entries) {
        final other = exercise.muscleShares[share.key];
        if (other != null) score += share.value < other ? share.value : other;
      }
      if (current != null && exercise.group == current.group) {
        score += _sameGroupBonus;
      }
      if (score > 0 && exercise.isAdded) score += _savedBonus;
      if (score > 0) scored.add((exercise, score));
    }
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final item in scored.take(_maxAlternatives)) item.$1];
  }

  WorkoutEntryEntity swapEntry(
    WorkoutEntryEntity entry,
    ExerciseCatalogEntry replacement, {
    required List<WorkoutSessionEntity> history,
  }) {
    final swapped = WorkoutEntryEntity.fromCatalog(
      replacement,
      id: '${replacement.id}-${DateTime.now().microsecondsSinceEpoch}',
      section: entry.section,
      sets: entry.targetSets,
    );
    final suggestion = WorkoutProgression.suggest(
      planned: swapped,
      history: WorkoutProgression.historyOf(history, replacement.id),
      weightStepKg: replacement.weightStepKg,
    );
    return swapped.copyWith(
      targetReps: suggestion.reps,
      targetWeightKg: suggestion.weightKg,
      groupId: entry.groupId,
    );
  }

  static Map<String, ExerciseCatalogEntry> _byId(
    List<ExerciseCatalogEntry> exercises,
  ) => {for (final exercise in exercises) exercise.id: exercise};

  Future<Map<String, ExerciseCatalogEntry>> _catalogMap() async =>
      _byId(await _catalogService.loadExercises());

  WorkoutPlanEntity? _planOf({
    required DateTime date,
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required Map<String, ExerciseCatalogEntry> catalog,
    YogaProfile? yoga,
    CalisthenicsProfile? calisthenics,
    GymProfile? gym,
    StartDose dose = StartDose.none,
    int? calisthenicsWeek,
  }) {
    if (!activeProgram.isActiveOn(date)) return null;
    final day = program.dayOn(
      activeProgram.programDateOf(date),
      activeProgram.weekdays,
    );
    if (day == null) return null;
    if (calisthenics != null) {
      return CalisthenicsPlanMapper.planOf(
        date: date,
        day: day,
        program: program,
        activeProgram: activeProgram,
        catalog: catalog,
        profile: calisthenics,
        week: calisthenicsWeek,
      );
    }
    if (gym != null) {
      return GymPlanMapper.planOf(
        date: date,
        day: day,
        program: program,
        activeProgram: activeProgram,
        catalog: catalog,
        profile: gym,
        week: calisthenicsWeek,
      );
    }
    if (yoga != null) {
      return _yogaPlanOf(
        date: date,
        day: day,
        program: program,
        activeProgram: activeProgram,
        catalog: catalog,
        profile: yoga,
      );
    }

    final week = activeProgram.weekAt(date);
    final repeatsAsSet =
        program.basedOn != null &&
        day.exercises.every((exercise) => exercise.isFixed);
    final phase = activeProgram.hasFixedLength && !repeatsAsSet
        ? ProgramPhase.of(week, activeProgram.totalWeeks)
        : null;
    final isDeload = phase?.isDeload ?? program.isDeloadWeek(week);
    final entries = <WorkoutEntryEntity>[];
    var mainIndex = 0;
    for (var index = 0; index < day.exercises.length; index++) {
      final planned = day.exercises[index];
      final exercise = catalog[planned.exerciseId];
      if (exercise == null) continue;
      final isMain = planned.section == WorkoutSectionKind.main;
      final baseSets = planned.sets ?? exercise.defaultSets;
      final setBoost =
          phase != null && isMain && mainIndex < ProgramPhase.peakLifts
          ? phase.setDelta
          : 0;
      if (isMain) mainIndex++;
      entries.add(
        WorkoutEntryEntity.fromCatalog(
          exercise,
          id: planned.entryId ?? '${planned.exerciseId}-$index',
          section: planned.section,
          sets: planned.isFixed
              ? baseSets
              : isDeload
              ? WorkoutProgression.deloadSetsOf(baseSets)
              : planned.section == WorkoutSectionKind.main
              ? dose.setsFor(baseSets + setBoost, week, date)
              : baseSets + setBoost,
          reps: planned.reps,
          restSeconds: planned.restSeconds,
          repsInReserve: phase != null && isMain
              ? (planned.repsInReserve ?? exercise.defaultRepsInReserve) +
                    phase.reserveDelta
              : planned.repsInReserve,
          weightKg: planned.weightKg,
        ).copyWith(
          name: planned.name,
          trackingMode: planned.isTimed ? TrackingMode.duration : null,
        ),
      );
    }
    if (entries.isEmpty) return null;
    final dayNumber = activeProgram.dayNumberAt(date);

    return WorkoutPlanEntity(
      id: '${program.id}-${AppDateUtils.dateKey(date)}',
      date: AppDateUtils.dateOnly(date),
      name: day.name,
      focus: day.focus,
      goal: day.goal,
      insight: phase != null
          ? phase.insightOf(
              programName: program.name,
              dayName: day.name,
              focus: day.focus,
              day: dayNumber,
              totalDays: activeProgram.totalDays,
            )
          : _insightOf(
              program: program,
              day: day,
              week: week,
              isDeload: isDeload,
            ),
      durationMinutes: day.durationMinutes,
      exercises: entries,
      programId: program.id,
      programLabel: phase != null
          ? '${program.name} · Day $dayNumber of ${activeProgram.totalDays} '
                '· ${phase.label}'
          : '${program.name} Program · Week $week'
                '${isDeload ? ' · Deload' : ''}',
      isDeload: isDeload,
    );
  }

  WorkoutPlanEntity? _yogaPlanOf({
    required DateTime date,
    required ProgramDayEntry day,
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required Map<String, ExerciseCatalogEntry> catalog,
    required YogaProfile profile,
  }) {
    if (!YogaPlanMapper.isCourse(program.course)) {
      return _yogaClassOf(
        date: date,
        day: day,
        program: program,
        activeProgram: activeProgram,
        profile: profile,
      );
    }
    final week = YogaCourseService.weekOf(activeProgram, date, profile);
    final courseWeek = YogaModuleData.weekAt(week);
    final classPlan = const YogaClassBuilder().build(
      week: week,
      minutes: day.durationMinutes,
      profile: profile,
    );
    final entries = YogaPlanMapper.entriesOf(classPlan, catalog);
    if (entries.isEmpty) return null;
    final cautionNotes = [
      for (final caution in profile.cautions)
        ?YogaModuleData.cautionNotes[caution],
    ];
    return WorkoutPlanEntity(
      id: '${program.id}-${AppDateUtils.dateKey(date)}',
      date: AppDateUtils.dateOnly(date),
      name: 'Hatha Class · Week $week',
      focus: courseWeek.title,
      goal: YogaModuleData.motto,
      insight: [
        'Week $week of the ${YogaModuleData.brand} Hatha course: '
            '${courseWeek.title}. ${courseWeek.summary}',
        ...cautionNotes,
      ].join('\n\n'),
      durationMinutes: classPlan.minutes,
      exercises: entries,
      programId: program.id,
      programLabel:
          '${program.name} · Week $week of ${YogaModuleData.weeks.length}',
    );
  }

  WorkoutPlanEntity? _yogaClassOf({
    required DateTime date,
    required ProgramDayEntry day,
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required YogaProfile profile,
  }) {
    final entries = YogaPlanMapper.entriesOfDay(day, profile);
    if (entries.isEmpty) return null;
    final week = activeProgram.weekAt(date);
    return WorkoutPlanEntity(
      id: '${program.id}-${AppDateUtils.dateKey(date)}',
      date: AppDateUtils.dateOnly(date),
      name: day.name,
      focus: day.focus,
      goal: day.goal.isEmpty ? YogaModuleData.motto : day.goal,
      insight: [
        'Week $week of ${program.weeks} in ${program.name}.',
        for (final caution in profile.cautions)
          ?YogaModuleData.cautionNotes[caution],
      ].join('\n\n'),
      durationMinutes: day.durationMinutes,
      exercises: entries,
      programId: program.id,
      programLabel: '${program.name} · Week $week of ${program.weeks}',
    );
  }

  String _insightOf({
    required WorkoutProgramEntity program,
    required ProgramDayEntry day,
    required int week,
    required bool isDeload,
  }) => isDeload
      ? 'Deload week $week of ${program.weeks}: WAVE cut your volume to about '
            '60% so your body can absorb the last block. Move well and leave '
            'the gym fresh.'
      : 'WAVE scheduled ${day.name} from your ${program.name} program, week '
            '$week of ${program.weeks}. Focus on ${day.focus.toLowerCase()} and '
            'keep the target reps in reserve on every set.';

  WorkoutEntryEntity entryFrom(
    ExerciseCatalogEntry exercise, {
    required WorkoutSectionKind section,
    int? sets,
    int? reps,
    int? restSeconds,
    double? weightKg,
  }) => WorkoutEntryEntity.fromCatalog(
    exercise,
    id: '${exercise.id}-${DateTime.now().microsecondsSinceEpoch}',
    section: section,
    sets: sets,
    reps: reps,
    restSeconds: restSeconds,
    weightKg: weightKg,
  );
}

class _CalendarKeys {
  const _CalendarKeys({required this.slotOf, required this.isEntries});

  final KeySlot Function(DateTime date, List<WorkoutEntryEntity> entries)
  slotOf;
  final bool Function(List<WorkoutEntryEntity> entries) isEntries;

  bool isPlan(WorkoutPlanEntity plan) => isEntries(plan.exercises);
}
