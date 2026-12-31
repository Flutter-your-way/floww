import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/gym/services/gym_profile_builder.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/wave/models/wave_plan_preview.dart';
import 'package:floww/core/workout/models/workout_plan_proposal.dart';
import 'package:floww/core/workout/models/workout_plan_request.dart';
import 'package:floww/core/workout/models/custom_plan.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/joint_safety.dart';
import 'package:floww/core/workout/services/plan_request_fit.dart';
import 'package:floww/core/workout/services/workout_metrics.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';

class WavePlanPreviewBuilder {
  const WavePlanPreviewBuilder._();

  static const int defaultDays = 30;
  static const int minDays = DateTime.daysPerWeek;
  static const int maxDays = 90;
  static const int _maxNamed = 6;
  static const String _nonBreakingSpace = '\u00A0';

  static int daysOf(WorkoutPlanRequest request, WorkoutProgramEntity program) {
    final wanted = request.previewDays > 0
        ? request.previewDays.clamp(minDays, maxDays)
        : request.planDays > 0
        ? request.planDays.clamp(minDays, maxDays)
        : defaultDays;
    return program.hasFixedLength && program.lengthDays < wanted
        ? program.lengthDays
        : wanted;
  }

  static List<WavePlanPreviewDay> weekOf(
    List<WorkoutPlanEntity> plans,
    DateTime start,
  ) => [
    for (var offset = 0; offset < minDays; offset++)
      _dayOf(AppDateUtils.addDays(start, offset), plans),
  ];

  static WavePlanPreview build({
    required WorkoutPlanProposal proposal,
    required WorkoutPlanRequest request,
    required Map<String, dynamic> details,
    required Map<String, dynamic> answers,
    required List<WorkoutPlanEntity> plans,
    required DateTime start,
    WorkoutProgramEntity? previous,
    bool isLater = false,
    CustomPlan? custom,
    String? customReason,
  }) {
    final program = proposal.program;
    final days = [
      for (var offset = 0; offset < daysOf(request, program); offset++)
        _dayOf(
          AppDateUtils.addDays(start, offset),
          plans,
          weights: _weightsOf(program),
        ),
    ];
    return WavePlanPreview(
      proposal: proposal,
      summary:
          '${_count(program.sessionsPerWeek, 'session')} a week · '
          '${lengthOf(program)} · ${program.level}',
      reasons: _reasonsOf(
        program,
        request,
        answers,
        previous,
        start: isLater ? start : null,
        avoided: custom?.avoided ?? const [],
      ),
      startsLater: isLater,
      notes: [
        ..._keptNotesOf(days),
        ?customReason,
        ...?custom?.notes,
        if (_stopsOwnProgram(proposal))
          'You run your own program now. Approving switches you to a plan '
              'from WAVE.',
        ..._notesOf(proposal, details, previous),
      ],
      days: days,
    );
  }

  static Map<(int, String), double> _weightsOf(WorkoutProgramEntity program) =>
      {
        for (final day in program.days)
          for (final entry in day.exercises)
            if (entry.weightKg case final weight?)
              (day.weekday, entry.exerciseId): weight,
      };

  static WavePlanPreviewDay _dayOf(
    DateTime date,
    List<WorkoutPlanEntity> plans, {
    Map<(int, String), double> weights = const {},
  }) {
    for (final plan in plans) {
      if (!AppDateUtils.isSameDay(plan.date, date)) continue;
      final mains = [
        for (final entry in plan.exercises)
          if (entry.section == WorkoutSectionKind.main) entry,
      ];
      return WavePlanPreviewDay(
        date: date,
        name: plan.name,
        minutes: plan.durationMinutes,
        isKept: plan.sessionId != null,
        exercises: [
          for (final entry in mains.isEmpty ? plan.exercises : mains)
            _exerciseOf(entry, weights[(date.weekday, entry.exerciseId)]),
        ],
      );
    }
    return WavePlanPreviewDay(date: date);
  }

  static String _exerciseOf(WorkoutEntryEntity entry, double? weightKg) {
    final isTimed = entry.trackingMode == TrackingMode.duration;
    final isLong =
        isTimed &&
        entry.targetReps > Duration.secondsPerMinute &&
        entry.targetReps % Duration.secondsPerMinute == 0;
    final amount = isLong
        ? '${entry.targetReps ~/ Duration.secondsPerMinute} min'
        : '${entry.targetReps}${isTimed ? ' s' : ''}';
    final load = weightKg == null
        ? ''
        : ', ${WorkoutMetrics.weightLabel(weightKg)} kg';
    final dose = '${entry.targetSets} × $amount$load'.replaceAll(
      ' ',
      _nonBreakingSpace,
    );
    return '${entry.name}${WavePlanPreviewDay.separator}$dose';
  }

  static bool _stopsOwnProgram(WorkoutPlanProposal proposal) =>
      proposal.changes['trainingSetup']?['coachLed'] == false;

  static List<String> _reasonsOf(
    WorkoutProgramEntity program,
    WorkoutPlanRequest request,
    Map<String, dynamic> answers,
    WorkoutProgramEntity? previous, {
    DateTime? start,
    List<String> avoided = const [],
  }) {
    final days = _weekdaysOf(program);
    final saved = WorkoutDiscipline.fromAnswers(answers);
    final style = PlanRequestFit.styleOf(request, saved);
    final joints = style == WorkoutDiscipline.yoga
        ? const <GymJoint>{}
        : GymProfileBuilder.painJointsOf(
            answers,
          ).difference({GymJoint.other, ...JointSafety.jointsIn(avoided)});
    final equipment = answers[GymProfileBuilder.equipmentKey];
    final sessions = program.sessionsPerWeek;
    final guarded = avoided.where(JointSafety.isJoint).toList();
    final left = avoided.where((term) => !guarded.contains(term)).toList();
    final named = [
      for (final day in request.dayFocus)
        for (final exercise in day.exercises) exercise.name,
    ];
    return [
      if (request.dayFocus.isNotEmpty)
        '${_joined([for (final day in request.dayFocus) '${OnboardingData.weekdays[day.weekday - 1]} ${day.label.toLowerCase()}'])}'
            ', as you asked.'
      else
        request.weekdays.isNotEmpty && _keepsTo(program, request.weekdays)
            ? 'Trains $days, on the days you asked for.'
            : program.sessionsPerWeek == DateTime.daysPerWeek
            ? 'Trains every day of the week.'
            : 'Trains $days, with the other days left to recover.',
      if (start != null)
        'Starts on ${dayLabelOf(start)}. Your current sessions stay until '
            'then.',
      if (named.isNotEmpty)
        'Includes ${_joined([...named.take(_maxNamed), if (named.length > _maxNamed) '${named.length - _maxNamed} more'])}, as you asked.',
      if (request.sets > 0 && request.reps > 0)
        'Every lift is ${request.sets} × ${request.reps}, as you asked.',
      if (left.isNotEmpty) 'Leaves out ${_joined(left)}, as you asked.',
      if (guarded.isNotEmpty) 'Works around ${_joined(guarded)}.',
      if (previous != null && previous.sessionsPerWeek != sessions)
        'Moves you from ${previous.sessionsPerWeek} to '
            '${_count(sessions, 'session')} a week.',
      if (style == WorkoutDiscipline.gym && equipment is String)
        'Exercises are picked for a ${equipment.toLowerCase()} setup.'
      else if (style != saved)
        'A ${style.label.toLowerCase()} plan, as you asked. Your saved '
            'training type stays ${saved.label}.',
      if (request.wantedGoal != null)
        'Sets, reps and rest are set for ${request.goal.toLowerCase()}.',
      if (joints.isNotEmpty)
        'Works around your '
            '${_joined([for (final joint in joints) joint.answer.toLowerCase()])}'
            ', using the pain you reported.',
      if (request.planDays == program.runDays)
        'Runs for ${lengthOf(program)}, as you asked, at '
            '${request.wantedLevel == null ? 'your ' : ''}${program.level} '
            'level.'
      else
        'Set at ${request.wantedLevel == null ? 'your ' : ''}${program.level} '
            'level and progresses over ${lengthOf(program)}.',
    ];
  }

  static List<String> _keptNotesOf(List<WavePlanPreviewDay> days) {
    final kept = days.where((day) => day.isKept).firstOrNull;
    if (kept == null) return const [];
    final next = days.where((day) => !day.isRest && !day.isKept).firstOrNull;
    return [
      'You are in the middle of ${kept.name} today, so it stays.'
          '${next == null ? '' : ' The new plan starts with ${next.name} on '
                    '${AppDateUtils.weekdayName(next.date)}.'}',
    ];
  }

  static List<String> _notesOf(
    WorkoutPlanProposal proposal,
    Map<String, dynamic> details,
    WorkoutProgramEntity? previous,
  ) {
    final program = proposal.program;
    return [
      if (previous != null &&
          _isSame(program, previous) &&
          !_differs(proposal, details))
        'This is the plan you already have. Approving restarts it from '
            'week 1.',
    ];
  }

  static bool _keepsTo(WorkoutProgramEntity program, List<int> weekdays) =>
      program.days.every((day) => weekdays.contains(day.weekday));

  static bool _isSame(WorkoutProgramEntity a, WorkoutProgramEntity b) {
    if (a.course != b.course || a.days.length != b.days.length) return false;
    for (var index = 0; index < a.days.length; index++) {
      final first = a.days[index];
      final second = b.days[index];
      if (first.weekday != second.weekday || first.name != second.name) {
        return false;
      }
      final moves = [for (final entry in first.exercises) entry.exerciseId];
      final others = [for (final entry in second.exercises) entry.exerciseId];
      if (moves.join(',') != others.join(',')) return false;
    }
    return true;
  }

  static bool _differs(
    WorkoutPlanProposal proposal,
    Map<String, dynamic> details,
  ) => '${proposal.replacedIn(details)}' != '${proposal.changes}';

  static String _weekdaysOf(WorkoutProgramEntity program) {
    final days = [for (final day in program.days) day.weekday]..sort();
    return _joined([for (final day in days) OnboardingData.weekdays[day - 1]]);
  }

  static String _joined(List<String> items) => items.length < 2
      ? items.join()
      : '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';

  static String dayLabelOf(DateTime date) =>
      '${AppDateUtils.weekdayName(date)} ${AppDateUtils.dayMonth(date)}';

  static String lengthOf(WorkoutProgramEntity program) => program.runsWholeWeeks
      ? _count(program.runDays ~/ DateTime.daysPerWeek, 'week')
      : _count(program.runDays, 'day');

  static String _count(int value, String unit) =>
      '$value $unit${value == 1 ? '' : 's'}';
}
