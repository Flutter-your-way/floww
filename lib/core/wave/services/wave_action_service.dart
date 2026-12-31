import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_profile_builder.dart';
import 'package:floww/core/workout/models/custom_plan.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/services/custom_plan_builder.dart';
import 'package:floww/core/workout/services/custom_week_planner.dart';
import 'package:floww/core/workout/services/plan_request_fit.dart';
import 'package:floww/core/wave/services/wave_workout_log_builder.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/models/water_log.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_profile_builder.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/models/habit_draft.dart';
import 'package:floww/core/health/services/health_log_service.dart';
import 'package:floww/core/profile/models/profile_edit_data.dart';
import 'package:floww/core/profile/services/profile_service.dart';
import 'package:floww/core/progress/services/progress_service.dart';
import 'package:floww/core/settings/services/settings_service.dart';
import 'package:floww/core/wave/models/wave_action.dart';
import 'package:floww/core/wave/models/wave_action_outcome.dart';
import 'package:floww/core/wave/models/wave_card_data.dart';
import 'package:floww/core/wave/models/wave_context.dart';
import 'package:floww/core/wave/models/wave_plan_build.dart';
import 'package:floww/core/wave/models/wave_plan_preview.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/wave/models/wave_undo.dart';
import 'package:floww/core/wave/services/wave_chat_service.dart';
import 'package:floww/core/wave/services/wave_plan_preview_builder.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';
import 'package:floww/core/workout/models/workout_plan_proposal.dart';
import 'package:floww/core/workout/models/workout_plan_request.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/models/workout_shift_offer.dart';
import 'package:floww/core/workout/services/exercise_name_matcher.dart';
import 'package:floww/core/workout/services/exercise_swap_finder.dart';
import 'package:floww/core/workout/services/joint_safety.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/workout/services/workout_plan_generator_service.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/workout/services/workout_program_service.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/core/workout/services/workout_shift_service.dart';

class WaveActionService {
  WaveActionService(
    this._chatService, {
    WorkoutCatalogService? catalogService,
    WorkoutProgramService? programService,
    WorkoutSessionService? sessionService,
    WorkoutPlanGeneratorService? generatorService,
    ProgressService? progressService,
    HealthLogService? healthLogService,
    SettingsService? settingsService,
    ProfileService? profileService,
    OnboardingAnswersService? answersService,
    WorkoutPlanService? planService,
  }) : _catalogService = catalogService ?? WorkoutCatalogService(),
       _programService = programService ?? WorkoutProgramService(),
       _sessionService = sessionService ?? WorkoutSessionService(),
       _generatorService = generatorService ?? WorkoutPlanGeneratorService(),
       _progressService = progressService ?? ProgressService(),
       _healthLogService = healthLogService ?? HealthLogService(),
       _settingsService = settingsService ?? SettingsService(),
       _profileService = profileService ?? ProfileService(),
       _answersService = answersService ?? OnboardingAnswersService() {
    _planService = planService ?? WorkoutPlanService(_catalogService);
    _shiftService = WorkoutShiftService(_planService);
  }

  static const WaveActionOutcome _sessionMovedOn = WaveActionOutcome(
    'Nothing To Undo',
    'That session is already finished or removed',
  );
  static const String _finishedKey = 'finished';
  static const int maxRescheduleDays = 14;
  static const String planUpdatedTitle = 'Your plan is updated';
  static const double _lighterLoad = 0.9;
  static const double _weightStepKg = 2.5;
  static const int _minSets = 1;
  static const int _minutesPerHour = 60;

  static const String _idsKey = 'ids';
  static const String _idKey = 'id';
  static const String _definitionKey = 'definition';
  static const String _daysKey = 'days';
  static const String _activeKey = 'active';
  static const String _planKey = 'plan';
  static const String _programKey = 'program';
  static const String _detailsKey = 'details';
  static const String _sessionKey = 'sessionId';
  static const String _entryKey = 'entryId';
  static const String _loggedAtKey = 'loggedAt';
  static const String _minutesKey = 'minutes';
  static const String _manualKey = 'manual';
  static const String _modeKey = 'mode';
  static const String _enabledKey = 'enabled';
  static const String _stepsKey = 'steps';
  static const String _sleepKey = 'sleep';
  static const String _waterKey = 'water';
  static const String _logsKey = 'logs';
  static const String _valueKey = 'value';

  final WaveChatService _chatService;
  final WorkoutCatalogService _catalogService;
  final WorkoutProgramService _programService;
  final WorkoutSessionService _sessionService;
  final WorkoutPlanGeneratorService _generatorService;
  final ProgressService _progressService;
  final HealthLogService _healthLogService;
  final SettingsService _settingsService;
  final ProfileService _profileService;
  final OnboardingAnswersService _answersService;
  late final WorkoutPlanService _planService;
  late final WorkoutShiftService _shiftService;

  DateTime get _today => AppDateUtils.dateOnly(DateTime.now());

  Future<WaveActionOutcome?> run(
    WaveAction action,
    WaveContext context, {
    WavePlanPreview? preview,
    List<String> said = const [],
  }) => switch (action.kind) {
    WaveActionKind.none => Future.value(),
    WaveActionKind.completeAllHabits => _completeHabits(null),
    WaveActionKind.completeHabit => _completeHabits(action.target),
    WaveActionKind.uncompleteHabit => _uncompleteHabit(action.target),
    WaveActionKind.logHabit => _logHabit(action.target, action.value),
    WaveActionKind.addHabit => _addHabit(action.habitDraft),
    WaveActionKind.editHabit => _editHabit(action.target, action.habitDraft),
    WaveActionKind.deleteHabit => _deleteHabit(action.target),
    WaveActionKind.logWater => _logWater(action.value),
    WaveActionKind.unlogWater => _unlogWater(context, action.value),
    WaveActionKind.logFood => _logFood(context, action),
    WaveActionKind.unlogFood => _unlogFood(context, action.target),
    WaveActionKind.createFood => _createFood(action),
    WaveActionKind.startWorkout => _startWorkout(context),
    WaveActionKind.completeWorkout => _completeWorkout(),
    WaveActionKind.cancelWorkout => _cancelWorkout(),
    WaveActionKind.logSet => _logSet(action),
    WaveActionKind.logWorkout => _logWorkout(action),
    WaveActionKind.swapExercise => _swapExercise(action, said),
    WaveActionKind.rescheduleWorkout => _reschedule(action.date),
    WaveActionKind.skipToday => _skipToday(),
    WaveActionKind.shiftPlan => _shiftPlan(),
    WaveActionKind.adjustIntensity => _adjustIntensity(action.intensity),
    WaveActionKind.regeneratePlan => _regeneratePlan(
      action.planRequest,
      preview,
    ),
    WaveActionKind.logWeight => _logWeight(action.value),
    WaveActionKind.logSleep => _logSleep(action.value),
    WaveActionKind.setFlowMode => _setFlowMode(action.mode),
    WaveActionKind.setReminder => _setReminder(action),
    WaveActionKind.updateTargets => _updateTargets(action.targets),
    WaveActionKind.undoLast => Future.value(),
    WaveActionKind.navigate => _navigate(action.destination),
  };

  WaveActionOutcome promptFor(WaveAction action) => switch (action.kind) {
    WaveActionKind.deleteHabit => WaveActionOutcome(
      'Delete ${action.target}?',
      'The habit leaves your list. Its history stays.',
    ),
    WaveActionKind.cancelWorkout => const WaveActionOutcome(
      'Discard this workout?',
      'Every set logged in today\'s session will be lost.',
    ),
    WaveActionKind.shiftPlan => const WaveActionOutcome(
      'Plan change ready',
      'Today\'s session moves to tomorrow and every later session slides '
          'back one day. Nothing changes in Workouts until you approve.',
    ),
    WaveActionKind.regeneratePlan => const WaveActionOutcome(
      'Your new plan',
      'Approving replaces your upcoming sessions from today. Workouts you '
          'logged stay in your history.',
    ),
    _ => const WaveActionOutcome('Confirm this change?', ''),
  };

  WaveActionOutcome dismissed(WaveAction action) => action.changesPlan
      ? const WaveActionOutcome(
          'Plan Not Changed',
          'Your current plan stays in Workouts',
        )
      : const WaveActionOutcome('Left As Is', 'Nothing was changed');

  Future<WaveActionOutcome> _completeHabits(String? title) async {
    final ids = await _chatService.completeHabits(title: title);
    if (ids.isEmpty) {
      return WaveActionOutcome(
        'Nothing To Tick',
        title == null || title.isEmpty
            ? 'Today\'s habits were already complete'
            : '$title was already complete',
      );
    }
    return WaveActionOutcome(
      'Habits Updated',
      ids.length == 1
          ? '1 habit marked complete for today'
          : '${ids.length} habits marked complete for today',
      undo: WaveUndo(WaveUndoKind.reopenHabits, {_idsKey: ids}),
    );
  }

  Future<WaveActionOutcome> _uncompleteHabit(String title) async {
    final ids = await _chatService.uncompleteHabits(title: title);
    if (ids.isEmpty) {
      return WaveActionOutcome('Nothing To Untick', 'I could not find $title');
    }
    return WaveActionOutcome(
      'Habit Unticked',
      '$title is back to not done',
      undo: WaveUndo(WaveUndoKind.completeHabits, {_idsKey: ids}),
    );
  }

  Future<WaveActionOutcome?> _logHabit(String title, double amount) async {
    if (amount <= 0) return null;
    final habit = await _chatService.logHabitAmount(title, amount);
    if (habit == null) {
      return WaveActionOutcome('Habit Not Found', 'I could not find $title');
    }
    return WaveActionOutcome(
      'Habit Progress Logged',
      '${habit.title} · ${_decimal(habit.value + amount)}/'
          '${_decimal(habit.target)} ${habit.metric.name}',
      undo: WaveUndo(WaveUndoKind.restoreHabitValue, {
        _idKey: habit.id,
        _valueKey: habit.value,
      }),
    );
  }

  Future<WaveActionOutcome?> _addHabit(HabitDraft? draft) async {
    if (draft == null) return null;
    final id = await _chatService.addHabit(draft);
    return WaveActionOutcome(
      'Habit Added',
      '${draft.title} · ${_targetLabel(draft)} per day',
      undo: WaveUndo(WaveUndoKind.deleteHabit, {_idKey: id}),
    );
  }

  Future<WaveActionOutcome?> _editHabit(String title, HabitDraft? draft) async {
    if (draft == null) return null;
    final edit = await _chatService.editHabit(title, draft);
    if (edit == null) {
      return WaveActionOutcome('Habit Not Found', 'I could not find $title');
    }
    return WaveActionOutcome(
      'Habit Updated',
      '${edit.saved.title} · ${_targetLabel(edit.saved)} per day',
      undo: WaveUndo(WaveUndoKind.restoreHabitEdit, {
        _definitionKey: edit.previous.toJson(),
      }),
    );
  }

  Future<WaveActionOutcome> _deleteHabit(String title) async {
    final deleted = await _chatService.deleteHabit(title);
    if (deleted == null) {
      return WaveActionOutcome('Habit Not Found', 'I could not find $title');
    }
    return WaveActionOutcome(
      'Habit Deleted',
      '${deleted.title} removed',
      undo: WaveUndo(WaveUndoKind.restoreHabit, {
        _definitionKey: deleted.toJson(),
      }),
    );
  }

  Future<WaveActionOutcome?> _logWater(double amountMl) async {
    if (amountMl <= 0) return null;
    final id = await _chatService.logWater(amountMl);
    return WaveActionOutcome(
      'Water Logged',
      '${amountMl.round()}ml added to today',
      tone: WaveConfirmationTone.water,
      undo: WaveUndo(WaveUndoKind.deleteWaterLogs, {
        _idsKey: [id],
      }),
    );
  }

  Future<WaveActionOutcome> _unlogWater(
    WaveContext context,
    double amountMl,
  ) async {
    final removed = await _chatService.unlogWater(context, amountMl);
    return WaveActionOutcome(
      removed.isEmpty ? 'Nothing To Remove' : 'Water Removed',
      removed.isEmpty
          ? 'No water logged today'
          : '${removed.fold(0.0, (total, log) => total + log.amountMl).round()}'
                'ml taken off today',
      tone: WaveConfirmationTone.water,
      undo: removed.isEmpty
          ? null
          : WaveUndo(WaveUndoKind.restoreWaterLogs, {
              _logsKey: [for (final log in removed) log.toJson()],
            }),
    );
  }

  Future<WaveActionOutcome> _logFood(
    WaveContext context,
    WaveAction action,
  ) async {
    final food = await _chatService.findFood(context, action.target);
    if (food == null) {
      return WaveActionOutcome(
        'Food Not Found',
        '${action.target} is not in your foods yet',
      );
    }

    final meal = action.meal;
    final slot = meal == null
        ? _chatService.currentMealSlot()
        : WaveChatService.slotOf(meal);
    final servings = action.servings < 1 ? 1 : action.servings;
    final ids = await _chatService.logFood(food, slot, servings: servings);

    return WaveActionOutcome(
      'Food Logged',
      '${ids.length} × ${food.name} added to ${slot.label.toLowerCase()}',
      undo: WaveUndo(WaveUndoKind.deleteFoodLogs, {_idsKey: ids}),
    );
  }

  Future<WaveActionOutcome> _unlogFood(WaveContext context, String name) async {
    final removed = await _chatService.unlogFood(context, name);
    return WaveActionOutcome(
      removed != null ? 'Food Removed' : 'Nothing To Remove',
      removed != null
          ? '${removed.food.name} taken off today'
          : 'I could not find $name in today\'s log',
      undo: removed == null
          ? null
          : WaveUndo(WaveUndoKind.restoreFoodLogs, {
              _logsKey: [removed.toJson()],
            }),
    );
  }

  Future<WaveActionOutcome?> _createFood(WaveAction action) async {
    final draft = action.foodDraft;
    if (draft == null) return null;
    final food = await _chatService.createFood(draft);
    return WaveActionOutcome(
      'Food Created',
      '${food.name} · ${food.calories.round()} kcal per '
          '${food.serving.isEmpty ? "serving" : food.serving}',
      undo: WaveUndo(WaveUndoKind.deleteCustomFood, {_idKey: food.id}),
    );
  }

  Future<WaveActionOutcome> _startWorkout(WaveContext context) async {
    final started = await _chatService.startWorkout(context);
    if (started == null) {
      return const WaveActionOutcome(
        'No Session Planned',
        'There is nothing scheduled for today',
      );
    }
    return WaveActionOutcome(
      started.isNew ? 'Workout Started' : 'Workout In Progress',
      started.session.name,
      link: WaveConfirmationAction.openWorkout,
      undo: started.isNew
          ? WaveUndo(WaveUndoKind.unstartWorkout, {
              _sessionKey: started.session.id,
            })
          : null,
    );
  }

  Future<WaveActionOutcome> _completeWorkout() async {
    final session = await _chatService.completeWorkout();
    return WaveActionOutcome(
      session != null ? 'Workout Completed' : 'Nothing In Progress',
      session?.name ?? 'Start a session first, then I can finish it',
      undo: _restoreSessionUndo(session),
    );
  }

  Future<WaveActionOutcome> _cancelWorkout() async {
    final session = await _chatService.cancelWorkout();
    return WaveActionOutcome(
      session != null ? 'Workout Cancelled' : 'Nothing In Progress',
      session != null
          ? '${session.name} discarded · start it again anytime today'
          : 'There is no started workout to cancel',
      undo: _restoreSessionUndo(session),
    );
  }

  static WaveUndo? _restoreSessionUndo(WorkoutSessionEntity? session) =>
      session == null
      ? null
      : WaveUndo(WaveUndoKind.restoreSession, {_sessionKey: session.toJson()});

  Future<WaveActionOutcome?> _logWorkout(WaveAction action) async {
    if (action.exercises.isEmpty && action.value <= 0) return null;
    await _catalogService.ensureSeeded();
    final log = WaveWorkoutLogBuilder.build(
      name: action.target,
      minutes: action.value.round(),
      logged: action.exercises,
      catalog: action.exercises.isEmpty
          ? const []
          : await _catalogService.loadExercises(),
    );
    final result = await _sessionService.logManualSession(
      name: log.name,
      exercises: log.exercises,
      durationSeconds: WaveWorkoutLogBuilder.secondsOf(log),
    );
    final count = log.exercises.length;
    return WaveActionOutcome(
      'Workout Logged',
      [
        '${log.name} · ${log.minutes} min',
        if (count > 0) '$count ${count == 1 ? 'exercise' : 'exercises'}',
        if (log.unknown.isNotEmpty)
          'not in your exercise list: ${log.unknown.join(', ')}',
      ].join(' · '),
      undo: WaveUndo(WaveUndoKind.unlogWorkout, {
        _sessionKey: result.session.id,
      }),
    );
  }

  Future<WaveActionOutcome> _logSet(WaveAction action) async {
    final session = await _sessionService.loadInProgressSession(_today);
    if (session == null) {
      return const WaveActionOutcome(
        'Nothing In Progress',
        'Start today\'s workout first, then I can log your sets',
      );
    }

    final entry = _entryToLog(session, action);
    if (entry == null) {
      return WaveActionOutcome(
        'Exercise Not Found',
        '${action.target} is not in this session',
      );
    }

    final amount = action.value.round();
    final set = LoggedSetEntry(
      reps: entry.isTimed ? 0 : amount,
      durationSeconds: entry.isTimed ? amount : null,
      weightKg: action.weightKg > 0 ? action.weightKg : null,
      loggedAt: DateTime.now(),
    );
    final updated = entry.copyWith(sets: [...entry.sets, set]);
    await _sessionService.saveProgress(
      session.copyWith(
        exercises: [
          for (final item in session.exercises)
            item.id == entry.id ? updated : item,
        ],
      ),
    );

    return WaveActionOutcome(
      'Set Logged',
      '${entry.name} · ${_setLabel(set, entry.isTimed)} · set '
          '${updated.workingSetCount}/${entry.targetSets}',
      undo: WaveUndo(WaveUndoKind.removeSet, {
        _sessionKey: session.id,
        _entryKey: entry.id,
        _loggedAtKey: AppDateUtils.isoKey(set.loggedAt),
      }),
    );
  }

  Future<WaveActionOutcome> _swapExercise(
    WaveAction action,
    List<String> said,
  ) async {
    final plan = await _todayPlan();
    final blocked = _blockedOutcome(plan);
    if (blocked != null || plan == null) return blocked!;

    final entry = _entryNamed(plan.exercises, action.target);
    if (entry == null || action.target.isEmpty) {
      return WaveActionOutcome(
        'Exercise Not Found',
        '${action.target} is not in today\'s plan',
      );
    }

    final joints = await _soreJointsOf(said);
    final catalog = await _catalogService.loadExercises();
    final options = ExerciseSwapFinder(
      planned: plan.exercises,
      catalog: catalog,
      joints: joints,
    ).optionsFor(entry);
    final named =
        _exerciseNamed(options, action.replacement) ??
        _exerciseNamed(catalog, action.replacement);
    final isWanted =
        named != null &&
        (!JointSafety.loads(named, joints) ||
            _isAskedFor(action.replacement, said));
    final replacement = isWanted ? named : options.firstOrNull;
    if (replacement == null) {
      return WaveActionOutcome(
        'No Alternative Found',
        'Open today\'s workout to swap ${entry.name} by hand',
      );
    }

    final days = await _planService.planDaysOf([plan.date]);
    final history = await _sessionService.loadRecentSessions();
    final swapped = _planService.swapEntry(
      entry,
      replacement,
      history: history,
    );
    await _planService.savePlan(
      plan.copyWithExercises([
        for (final item in plan.exercises) item.id == entry.id ? swapped : item,
      ]),
    );

    return WaveActionOutcome(
      'Exercise Swapped',
      '${entry.name} → ${replacement.name}',
      undo: WaveUndo(WaveUndoKind.restorePlanDays, {_daysKey: days}),
    );
  }

  Future<Set<GymJoint>> _soreJointsOf(List<String> said) async => {
    ...GymProfileBuilder.painJointsOf(
      OnboardingAnswersService.answersOf(await _answersService.loadDetails()),
    ),
    ...JointSafety.jointsIn(said),
  };

  static bool _isAskedFor(String name, List<String> said) =>
      said.any((text) => ExerciseNameMatcher.mentions(text, name));

  Future<WaveActionOutcome> _adjustIntensity(WaveIntensity intensity) async {
    final plan = await _todayPlan();
    final blocked = _blockedOutcome(plan);
    if (blocked != null || plan == null) return blocked!;

    final lighter = intensity == WaveIntensity.lighter;
    final days = await _planService.planDaysOf([plan.date]);
    var changed = 0;
    final exercises = [
      for (final entry in plan.exercises)
        if (entry.section == WorkoutSectionKind.main)
          () {
            changed++;
            return lighter ? _lighter(entry) : _harder(entry);
          }()
        else
          entry,
    ];
    if (changed == 0) {
      return const WaveActionOutcome(
        'Nothing To Adjust',
        'Today\'s session has no main lifts',
      );
    }

    await _planService.savePlan(
      plan.copyWith(
        exercises: exercises,
        insight:
            '${plan.insight}\n'
            '${lighter ? 'WAVE lightened today on request: one set fewer and about 10% less weight on each main lift.' : 'WAVE added one set to each main lift on request.'}',
      ),
    );

    return WaveActionOutcome(
      lighter ? 'Session Lightened' : 'Session Pushed',
      lighter
          ? 'One set fewer and ~10% less weight on $changed main lifts'
          : 'One extra set on $changed main lifts',
      undo: WaveUndo(WaveUndoKind.restorePlanDays, {_daysKey: days}),
    );
  }

  Future<WaveActionOutcome> _skipToday() async {
    final plan = await _todayPlan();
    if (plan == null) {
      return const WaveActionOutcome(
        'Already A Rest Day',
        'There is no session planned for today',
      );
    }
    final blocked = _blockedOutcome(plan);
    if (blocked != null) return blocked;

    final days = await _planService.planDaysOf([plan.date]);
    await _planService.skipDay(plan.date);
    return WaveActionOutcome(
      'Rest Day Set',
      '${plan.name} skipped · the rest of your plan stays put',
      undo: WaveUndo(WaveUndoKind.restorePlanDays, {_daysKey: days}),
    );
  }

  Future<WaveActionOutcome> _reschedule(DateTime? date) async {
    final today = _today;
    if (date == null ||
        !date.isAfter(today) ||
        date.isAfter(AppDateUtils.addDays(today, maxRescheduleDays))) {
      return const WaveActionOutcome(
        'Pick Another Day',
        'I can move today\'s session to any day in the next two weeks',
      );
    }

    final days = await _planService.planDaysOf([today, date]);
    final active = (await _programService.loadState()).activeProgram;
    final plan = await _planService.ensurePlanFor(today, activeProgram: active);
    final blocked = _blockedOutcome(plan);
    if (blocked != null || plan == null) return blocked!;

    final other = await _planService.ensurePlanFor(date, activeProgram: active);
    await _planService.movePlan(plan, date, swapWith: other);

    final when = AppDateUtils.relativeDay(date);
    return WaveActionOutcome(
      'Workout Moved',
      other == null
          ? '${plan.name} moved to $when'
          : '${plan.name} moved to $when · ${other.name} moved to today',
      undo: WaveUndo(WaveUndoKind.restorePlanDays, {_daysKey: days}),
    );
  }

  Future<WaveActionOutcome> _shiftPlan() async {
    final active = (await _programService.loadState()).activeProgram;
    if (active == null) {
      return const WaveActionOutcome(
        'No Active Program',
        'Shifting needs a program. Ask me to skip today instead',
      );
    }
    final plan = await _planService.ensurePlanFor(
      _today,
      activeProgram: active,
    );
    final blocked = _blockedOutcome(plan);
    if (blocked != null || plan == null) return blocked!;

    await _shiftService.apply(
      WorkoutShiftOffer(kind: WorkoutShiftKind.postpone, plan: plan),
      active,
    );
    return WaveActionOutcome(
      planUpdatedTitle,
      '${plan.name} moved to tomorrow · later sessions slid back a day',
      link: WaveConfirmationAction.openPlan,
      undo: WaveUndo(WaveUndoKind.unshiftPlan, {
        _activeKey: active.toJson(),
        _planKey: plan.toJson(),
      }),
    );
  }

  Future<WavePlanPreview> previewPlan(
    WorkoutPlanRequest request, {
    WavePlanBuildListener? onStep,
  }) async {
    onStep?.call(WavePlanBuildStep.request, const []);
    await _catalogService.ensureSeeded();
    final base = await _generatorService.preview(request);
    onStep?.call(WavePlanBuildStep.exercises, const []);
    final details = await _answersService.loadDetails();
    final answers = OnboardingAnswersService.answersOf(base.appliedTo(details));
    final start = request.startOn(_today);
    final saved = WorkoutDiscipline.fromAnswers(answers);

    Future<List<WorkoutPlanEntity>> plansOf(WorkoutPlanProposal proposal) =>
        _planService.previewPlans(
          program: proposal.program,
          activeProgram: _programService.activeEntryFor(
            proposal.program,
            startDate: start,
          ),
          answers: answers,
          start: start,
          days: WavePlanPreviewBuilder.daysOf(request, proposal.program),
          newExercises: proposal.newExercises,
        );

    CustomPlan? custom;
    String? reason;
    var proposal = base;
    if (PlanRequestFit.isMetBy(base.program, request, saved)) {
      if (request.planDays > 0) {
        proposal = base.withProgram(base.program.sizedTo(request.planDays));
      }
    } else {
      custom = await _customPlanOf(base, request, answers);
      reason = request.dayFocus.isEmpty
          ? PlanRequestFit.reasonAgainst(base.program, request)
          : null;
    }
    if (custom != null) proposal = _proposalOf(base, custom);
    var plans = await plansOf(proposal);
    if (custom == null && PlanRequestFit.missesMinutes(request, plans)) {
      custom = await _customPlanOf(base, request, answers);
      reason = PlanRequestFit.minutesReason(request);
      proposal = _proposalOf(base, custom);
      plans = await plansOf(proposal);
    }
    if (plans.isEmpty) throw StateError('The new plan has no sessions.');
    onStep?.call(
      WavePlanBuildStep.checks,
      WavePlanPreviewBuilder.weekOf(plans, start),
    );
    final active = (await _programService.loadState()).activeProgram;
    return WavePlanPreviewBuilder.build(
      proposal: proposal,
      request: request,
      details: details,
      answers: answers,
      plans: plans,
      start: start,
      isLater: start.isAfter(_today),
      custom: custom,
      customReason: reason,
      previous: active == null
          ? null
          : await _catalogService.programById(active.id),
    );
  }

  static WorkoutPlanProposal _proposalOf(
    WorkoutPlanProposal base,
    CustomPlan custom,
  ) => base.withProgram(custom.program, newExercises: custom.newExercises);

  Future<CustomPlan> _customPlanOf(
    WorkoutPlanProposal base,
    WorkoutPlanRequest request,
    Map<String, dynamic> answers,
  ) async {
    final saved = WorkoutDiscipline.fromAnswers(answers);
    final style = PlanRequestFit.styleOf(request, saved);
    final profile = await _planService.gymProfileFor(answers);
    return CustomPlanBuilder(
      request: request,
      days: CustomWeekPlanner.daysOf(
        request: request,
        base: base.program,
        answers: answers,
        style: style,
      ),
      profile: saved == WorkoutDiscipline.calisthenics
          ? profile.copyWith(
              level: CalisthenicsPlacement.levelOfProfile(
                CalisthenicsProfileBuilder.profileOf(answers),
              ),
            )
          : profile,
      answers: answers,
      goal:
          request.wantedGoal ??
          switch (style) {
            WorkoutDiscipline.gym when saved == style => base.program.goal,
            WorkoutDiscipline.gym => ProgramGoal.muscle,
            WorkoutDiscipline.calisthenics => ProgramGoal.home,
            WorkoutDiscipline.yoga => ProgramGoal.mobility,
          },
      style: style,
      catalog: await _catalogService.loadExercises(),
    ).build();
  }

  Future<WaveActionOutcome> _regeneratePlan(
    WorkoutPlanRequest request,
    WavePlanPreview? preview,
  ) async {
    await _catalogService.ensureSeeded();
    final proposal = (preview ?? await previewPlan(request)).proposal;
    final program = proposal.program;
    final active = (await _programService.loadState()).activeProgram;
    final previous = active == null
        ? null
        : await _catalogService.programById(active.id);
    final details = await _answersService.loadDetails();
    final start = request.startOn(_today);
    final startsLater = start.isAfter(_today);
    final finished = await _planService.applyProgram(
      program: program,
      activeProgram: _programService.activeEntryFor(program, startDate: start),
      answers: OnboardingAnswersService.answersOf(proposal.appliedTo(details)),
      details: proposal.changes,
      from: start,
      newExercises: proposal.newExercises,
    );
    final sessions = program.sessionsPerWeek;
    return WaveActionOutcome(
      planUpdatedTitle,
      '$sessions ${sessions == 1 ? 'session' : 'sessions'} a week for '
      '${WavePlanPreviewBuilder.lengthOf(program)}, from '
      '${startsLater ? WavePlanPreviewBuilder.dayLabelOf(start) : 'today'}. '
      '${startsLater ? 'Your current sessions stay until then' : 'Your previous plan is replaced'}',
      link: WaveConfirmationAction.openPlan,
      undo: WaveUndo(WaveUndoKind.restoreProgram, {
        _activeKey: active?.toJson(),
        _programKey: previous?.toJson(),
        _detailsKey: proposal.replacedIn(details),
        if (finished != null) _finishedKey: finished.toJson(),
      }),
    );
  }

  Future<WaveActionOutcome?> _logWeight(double weightKg) async {
    if (weightKg <= 0) return null;
    final id = await _progressService.addWeightLog(weightKg, DateTime.now());
    return WaveActionOutcome(
      'Weight Logged',
      '${_decimal(weightKg)} kg recorded for today',
      undo: WaveUndo(WaveUndoKind.deleteWeightLog, {_idKey: id}),
    );
  }

  Future<WaveActionOutcome?> _logSleep(double hours) async {
    if (hours <= 0) return null;
    final today = _today;
    final previous = await _healthLogService.loadSleep(today);
    final minutes = (hours * _minutesPerHour).round();
    await _healthLogService.saveSleep(
      today,
      HealthSleepRecord(minutes: minutes, manualMinutes: minutes),
    );
    return WaveActionOutcome(
      'Sleep Logged',
      '${_sleepLabel(minutes)} for last night',
      undo: WaveUndo(WaveUndoKind.restoreSleep, {
        _minutesKey: previous.minutes,
        _manualKey: previous.manualMinutes,
      }),
    );
  }

  Future<WaveActionOutcome?> _setFlowMode(WaveFlowModeChoice choice) async {
    final mode = switch (choice) {
      WaveFlowModeChoice.flow => AppThemeMode.flow,
      WaveFlowModeChoice.steady => AppThemeMode.steady,
      WaveFlowModeChoice.restore => AppThemeMode.restore,
      WaveFlowModeChoice.auto || WaveFlowModeChoice.none => null,
    };
    if (choice == WaveFlowModeChoice.none) return null;

    final today = _today;
    final previous = await _settingsService.loadFlowModeOverride(today);
    await _settingsService.setFlowModeOverride(today, mode);
    return WaveActionOutcome(
      mode == null ? 'Mode On Auto' : 'Mode Set',
      mode == null
          ? 'Your FLOWW Score picks today\'s mode again'
          : '${mode.name.toUpperCase()} for the rest of today',
      undo: WaveUndo(WaveUndoKind.restoreFlowMode, {_modeKey: previous?.name}),
    );
  }

  Future<WaveActionOutcome> _setReminder(WaveAction action) async {
    final id = action.reminder;
    if (!_settingsService.isNotificationId(id)) {
      return const WaveActionOutcome(
        'Reminder Not Found',
        'Open Notifications in Settings to manage reminders',
      );
    }
    final previous = await _settingsService.notificationEnabled(id);
    await _saveReminder(id, action.enabled);
    final title = _settingsService.notificationTitleOf(id);
    return WaveActionOutcome(
      action.enabled ? 'Reminder On' : 'Reminder Off',
      '$title turned ${action.enabled ? 'on' : 'off'}',
      undo: WaveUndo(WaveUndoKind.restoreReminder, {
        _idKey: id,
        _enabledKey: previous,
      }),
    );
  }

  Future<WaveActionOutcome?> _updateTargets(WaveTargetsDraft targets) async {
    final account = await _profileService.loadAccount();
    final specs = ProfileService.dailyTargetSpecsOf(account);
    final previous = DailyTargetsDraft(specs: specs);

    double next(DailyTarget target, double requested) {
      final spec = specs.firstWhere((spec) => spec.target == target);
      if (requested <= 0) return spec.value;
      final snapped =
          ((requested - spec.min) / spec.step).round() * spec.step + spec.min;
      return ProfileService.clampTarget(snapped, spec.min, spec.max);
    }

    final updated = [
      for (final spec in specs)
        spec.copyWith(
          value: next(spec.target, switch (spec.target) {
            DailyTarget.steps => targets.steps,
            DailyTarget.sleep => targets.sleepHours,
            DailyTarget.water => targets.waterLiters,
          }),
        ),
    ];
    await _profileService.saveDailyTargets(DailyTargetsDraft(specs: updated));

    final changes = [
      for (var index = 0; index < specs.length; index++)
        if (specs[index].value != updated[index].value)
          '${updated[index].title} ${_decimal(updated[index].value)} '
              '${updated[index].unit}',
    ];
    return WaveActionOutcome(
      changes.isEmpty ? 'Targets Unchanged' : 'Targets Updated',
      changes.isEmpty ? 'Those targets were already set' : changes.join(' · '),
      undo: changes.isEmpty
          ? null
          : WaveUndo(WaveUndoKind.restoreTargets, {
              _stepsKey: previous.valueOf(DailyTarget.steps),
              _sleepKey: previous.valueOf(DailyTarget.sleep),
              _waterKey: previous.valueOf(DailyTarget.water),
            }),
    );
  }

  Future<WaveActionOutcome?> _navigate(WaveDestination destination) async {
    if (destination == WaveDestination.none) return null;
    return WaveActionOutcome(
      'Opening ${destinationLabelOf(destination)}',
      'Tap Open to go back there anytime',
      destination: destination,
    );
  }

  static WaveUndo planDaysUndo(Map<String, Map<String, dynamic>?> days) =>
      WaveUndo(WaveUndoKind.restorePlanDays, {_daysKey: days});

  Future<WaveActionOutcome> undo(WaveUndo undo) async {
    switch (undo.kind) {
      case WaveUndoKind.deleteWaterLogs:
        await _chatService.deleteWaterLogs(undo.stringsOf(_idsKey));
      case WaveUndoKind.deleteFoodLogs:
        await _chatService.deleteFoodLogs(undo.stringsOf(_idsKey));
      case WaveUndoKind.deleteCustomFood:
        await _chatService.deleteCustomFood(undo.stringOf(_idKey) ?? '');
      case WaveUndoKind.reopenHabits:
        await _chatService.setHabitsCompleted(
          undo.stringsOf(_idsKey),
          completed: false,
        );
      case WaveUndoKind.completeHabits:
        await _chatService.setHabitsCompleted(
          undo.stringsOf(_idsKey),
          completed: true,
        );
      case WaveUndoKind.deleteHabit:
        await _chatService.deleteHabitById(undo.stringOf(_idKey) ?? '');
      case WaveUndoKind.restoreHabit || WaveUndoKind.restoreHabitEdit:
        final definition = undo.mapOf(_definitionKey);
        if (definition != null) {
          await _chatService.restoreHabit(HabitDefinition.fromJson(definition));
        }
      case WaveUndoKind.deleteWeightLog:
        await _progressService.deleteWeightLog(undo.stringOf(_idKey) ?? '');
      case WaveUndoKind.restoreSleep:
        await _healthLogService.saveSleep(
          _today,
          HealthSleepRecord(
            minutes: (undo.numberOf(_minutesKey) ?? 0).round(),
            manualMinutes: undo.numberOf(_manualKey)?.round(),
          ),
        );
      case WaveUndoKind.restorePlanDays:
        await _planService.restorePlanDays(_planDaysOf(undo.mapOf(_daysKey)));
      case WaveUndoKind.restoreProgram:
        await _restoreProgram(undo);
      case WaveUndoKind.unshiftPlan:
        final active = undo.mapOf(_activeKey);
        final plan = undo.mapOf(_planKey);
        if (active != null && plan != null) {
          await _planService.restoreToToday(
            today: _today,
            restored: ActiveProgramEntry.fromJson(active),
            postponed: WorkoutPlanEntity.fromJson(plan),
          );
        }
      case WaveUndoKind.removeSet:
        await _removeSet(undo);
      case WaveUndoKind.restoreFlowMode:
        await _settingsService.setFlowModeOverride(
          _today,
          AppThemeMode.values.asNameMap()[undo.stringOf(_modeKey)],
        );
      case WaveUndoKind.restoreReminder:
        await _saveReminder(
          undo.stringOf(_idKey) ?? '',
          undo.data[_enabledKey] == true,
        );
      case WaveUndoKind.restoreTargets:
        await _restoreTargets(undo);
      case WaveUndoKind.restoreFoodLogs:
        await _chatService.restoreFoodLogs([
          for (final log in undo.mapsOf(_logsKey)) FoodLog.fromJson(log),
        ]);
      case WaveUndoKind.restoreWaterLogs:
        await _chatService.restoreWaterLogs([
          for (final log in undo.mapsOf(_logsKey)) WaterLog.fromJson(log),
        ]);
      case WaveUndoKind.restoreHabitValue:
        await _chatService.setHabitValue(
          undo.stringOf(_idKey) ?? '',
          undo.numberOf(_valueKey) ?? 0,
        );
      case WaveUndoKind.unstartWorkout:
        final isDiscarded = await _chatService.unstartWorkout(
          undo.stringOf(_sessionKey) ?? '',
        );
        if (!isDiscarded) return _sessionMovedOn;
      case WaveUndoKind.restoreSession:
        final session = undo.mapOf(_sessionKey);
        if (session != null) {
          await _chatService.restoreSession(
            WorkoutSessionEntity.fromJson(session),
          );
        }
      case WaveUndoKind.unlogWorkout:
        final session = await _sessionService.loadSession(
          undo.stringOf(_sessionKey) ?? '',
        );
        if (session == null) return _sessionMovedOn;
        await _sessionService.unlogSession(session);
    }
    return WaveActionOutcome.undone;
  }

  static String destinationLabelOf(WaveDestination destination) =>
      switch (destination) {
        WaveDestination.none || WaveDestination.home => 'Home',
        WaveDestination.nutrition => 'Nutrition',
        WaveDestination.workout => 'Workouts',
        WaveDestination.habits => 'Habits',
        WaveDestination.progress => 'Progress',
        WaveDestination.todaysWorkout => 'Today\'s Workout',
        WaveDestination.activeWorkout => 'Active Workout',
        WaveDestination.dietPlan => 'Diet Plan',
        WaveDestination.weeklyNutritionReport => 'Weekly Nutrition Report',
        WaveDestination.habitCalendar => 'Habit Calendar',
        WaveDestination.foodScan => 'Food Scan',
        WaveDestination.muscleRecovery => 'Muscle Recovery',
        WaveDestination.achievements => 'Achievements',
        WaveDestination.profile => 'Profile',
        WaveDestination.editPersonalInfo => 'Personal Info',
        WaveDestination.editDailyTargets => 'Daily Targets',
        WaveDestination.connectedApps => 'Connected Apps',
        WaveDestination.notificationSettings => 'Notifications',
        WaveDestination.units => 'Units',
        WaveDestination.privacyData => 'Privacy & Data',
        WaveDestination.waveMemory => 'WAVE Memory',
        WaveDestination.premium => 'Premium',
      };

  Future<WorkoutPlanEntity?> _todayPlan() async {
    final active = (await _programService.loadState()).activeProgram;
    return _planService.ensurePlanFor(_today, activeProgram: active);
  }

  WaveActionOutcome? _blockedOutcome(WorkoutPlanEntity? plan) {
    if (plan == null) {
      return const WaveActionOutcome(
        'No Session Planned',
        'There is no workout scheduled for today',
      );
    }
    if (plan.sessionId != null) {
      return const WaveActionOutcome(
        'Session Already Started',
        'Plan changes only work before today\'s workout starts',
      );
    }
    return null;
  }

  Future<void> _saveReminder(String id, bool enabled) async {
    final saved = await _settingsService.setNotificationEnabled(id, enabled);
    if (!saved) throw StateError('Could not save the reminder.');
  }

  Future<void> _restoreProgram(WaveUndo undo) async {
    final details = WorkoutPlanProposal.sectionsOf(undo.data[_detailsKey]);
    final json = undo.mapOf(_activeKey);
    if (json == null) {
      await _answersService.saveDetails(details);
      await _planService.clearUpcoming(_today, stopProgram: true);
      return;
    }
    final active = ActiveProgramEntry.fromJson(json);
    final saved = undo.mapOf(_programKey);
    final program = saved == null
        ? await _catalogService.programById(active.id)
        : WorkoutProgramEntity.fromJson(saved);
    if (program == null) throw StateError('Previous program is gone.');
    final restored = WorkoutPlanProposal(program: program, changes: details);
    await _planService.applyProgram(
      program: program,
      activeProgram: active,
      answers: OnboardingAnswersService.answersOf(
        restored.appliedTo(await _answersService.loadDetails()),
      ),
      details: details,
      from: _today,
      finishedToday: _finishedTodayOf(undo),
    );
  }

  WorkoutPlanEntity? _finishedTodayOf(WaveUndo undo) {
    final json = undo.mapOf(_finishedKey);
    if (json == null) return null;
    final plan = WorkoutPlanEntity.fromJson(json);
    return AppDateUtils.isSameDay(plan.date, _today) ? plan : null;
  }

  Future<void> _removeSet(WaveUndo undo) async {
    final session = await _sessionService.loadSession(
      undo.stringOf(_sessionKey) ?? '',
    );
    final entryId = undo.stringOf(_entryKey);
    final loggedAt = undo.stringOf(_loggedAtKey);
    if (session == null || entryId == null || loggedAt == null) return;
    await _sessionService.saveProgress(
      session.copyWith(
        exercises: [
          for (final entry in session.exercises)
            entry.id == entryId
                ? entry.copyWith(
                    sets: [
                      for (final set in entry.sets)
                        if (AppDateUtils.isoKey(set.loggedAt) != loggedAt) set,
                    ],
                  )
                : entry,
        ],
      ),
    );
  }

  Future<void> _restoreTargets(WaveUndo undo) async {
    final account = await _profileService.loadAccount();
    final specs = ProfileService.dailyTargetSpecsOf(account);
    await _profileService.saveDailyTargets(
      DailyTargetsDraft(
        specs: [
          for (final spec in specs)
            spec.copyWith(
              value:
                  undo.numberOf(switch (spec.target) {
                    DailyTarget.steps => _stepsKey,
                    DailyTarget.sleep => _sleepKey,
                    DailyTarget.water => _waterKey,
                  }) ??
                  spec.value,
            ),
        ],
      ),
    );
  }

  static Map<String, Map<String, dynamic>?> _planDaysOf(
    Map<String, dynamic>? days,
  ) => {
    for (final day in (days ?? const <String, dynamic>{}).entries)
      day.key: day.value is Map
          ? Map<String, dynamic>.from(day.value as Map)
          : null,
  };

  static WorkoutEntryEntity? _entryNamed(
    List<WorkoutEntryEntity> entries,
    String name,
  ) {
    final wanted = name.trim().toLowerCase();
    if (wanted.isEmpty) return null;
    return entries
        .where(
          (entry) =>
              entry.name.toLowerCase().contains(wanted) ||
              wanted.contains(entry.name.toLowerCase()),
        )
        .firstOrNull;
  }

  static WorkoutEntryEntity? _entryToLog(
    WorkoutSessionEntity session,
    WaveAction action,
  ) {
    if (action.target.trim().isNotEmpty) {
      return _entryNamed(session.exercises, action.target);
    }
    final mains = [
      for (final entry in session.exercises)
        if (entry.section == WorkoutSectionKind.main) entry,
    ];
    final entries = mains.isEmpty ? session.exercises : mains;
    final open = [
      for (final entry in entries)
        if (!entry.isDone) entry,
    ];
    return open
            .where((entry) => entry.id == session.currentEntryId)
            .firstOrNull ??
        (action.weightKg > 0
            ? open.where((entry) => !entry.isBodyweight).firstOrNull ??
                  open.where((entry) => !entry.isTimed).firstOrNull
            : null) ??
        open.firstOrNull ??
        entries.lastOrNull;
  }

  static ExerciseCatalogEntry? _exerciseNamed(
    List<ExerciseCatalogEntry> exercises,
    String name,
  ) {
    final wanted = name.trim().toLowerCase();
    if (wanted.isEmpty) return null;
    return exercises
            .where((exercise) => exercise.name.toLowerCase() == wanted)
            .firstOrNull ??
        exercises
            .where(
              (exercise) =>
                  exercise.name.toLowerCase().contains(wanted) ||
                  wanted.contains(exercise.name.toLowerCase()),
            )
            .firstOrNull;
  }

  static WorkoutEntryEntity _lighter(WorkoutEntryEntity entry) {
    final weight = entry.targetWeightKg;
    return entry.copyWith(
      targetSets: entry.targetSets > _minSets
          ? entry.targetSets - 1
          : entry.targetSets,
      targetWeightKg: weight == null
          ? null
          : ((weight * _lighterLoad) / _weightStepKg).round() * _weightStepKg,
    );
  }

  static WorkoutEntryEntity _harder(WorkoutEntryEntity entry) =>
      entry.copyWith(targetSets: entry.targetSets + 1);

  static String _setLabel(LoggedSetEntry set, bool isTimed) {
    final effort = isTimed
        ? '${set.durationSeconds ?? 0}s'
        : '${set.reps} reps';
    final weight = set.weightKg;
    return weight == null ? effort : '$effort × ${_decimal(weight)}kg';
  }

  static String _targetLabel(HabitDraft draft) =>
      '${_decimal(draft.target)} ${draft.metric.name}';

  static String _sleepLabel(int minutes) {
    final hours = minutes ~/ _minutesPerHour;
    final rest = minutes % _minutesPerHour;
    return rest == 0 ? '${hours}h' : '${hours}h ${rest}m';
  }

  static String _decimal(double value) => value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);
}
