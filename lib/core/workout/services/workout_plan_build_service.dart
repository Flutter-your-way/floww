import 'package:flutter/foundation.dart';

import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_plan_build_step.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/workout/services/workout_plan_generator_service.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/workout/services/workout_program_service.dart';

class WorkoutPlanBuildService {
  WorkoutPlanBuildService({
    WorkoutPlanGeneratorService? generatorService,
    WorkoutProgramService? programService,
    WorkoutCatalogService? catalogService,
    WorkoutPlanService? planService,
    OnboardingAnswersService? answersService,
  }) : _generatorService = generatorService ?? WorkoutPlanGeneratorService(),
       _programService = programService ?? WorkoutProgramService(),
       _catalogService = catalogService ?? WorkoutCatalogService(),
       _answersService = answersService ?? OnboardingAnswersService(),
       _planService =
           planService ??
           WorkoutPlanService(catalogService ?? WorkoutCatalogService());

  static const int longPlanDays = 90;

  static Future<bool>? _renewal;

  static Future<WorkoutProgramEntity>? _building;

  static bool get isBuilding => _building != null;

  final WorkoutPlanGeneratorService _generatorService;
  final WorkoutProgramService _programService;
  final WorkoutCatalogService _catalogService;
  final WorkoutPlanService _planService;
  final OnboardingAnswersService _answersService;

  static bool wantsLongPlan(Map<String, dynamic> answers) =>
      WorkoutDiscipline.fromAnswers(answers) == WorkoutDiscipline.gym &&
      answers[OnboardingData.gymPlanLengthId] == OnboardingData.threeMonthPlan;

  static bool hasEnded(WorkoutStateEntity state, DateTime date) {
    final active = state.activeProgram;
    return active != null && active.hasEndedBy(date);
  }

  static bool isGeneratedActive(WorkoutStateEntity state) {
    final active = state.activeProgram;
    return active != null && active.id == state.generatedProgramId;
  }

  static const String loggingModeMessage =
      'You run your own program. Log your sessions and WAVE tracks the '
      'load, food and recovery around them.';

  static bool isLoggingMode(Map<String, dynamic> answers) =>
      OnboardingData.isCoachLed(answers);

  Future<WorkoutProgramEntity> build({
    Map<String, dynamic>? answers,
    ValueChanged<WorkoutPlanBuildStep>? onStep,
    bool replaceUpcoming = false,
  }) => _building ??= _build(
    answers: answers,
    onStep: onStep,
    replaceUpcoming: replaceUpcoming,
  ).whenComplete(() => _building = null);

  Future<WorkoutProgramEntity> _build({
    Map<String, dynamic>? answers,
    ValueChanged<WorkoutPlanBuildStep>? onStep,
    required bool replaceUpcoming,
  }) async {
    final loaded = answers ?? await _answers();
    if (isLoggingMode(loaded)) throw WorkoutException(loggingModeMessage);
    onStep?.call(WorkoutPlanBuildStep.generating);
    final generated = await _generatorService.generate();
    onStep?.call(WorkoutPlanBuildStep.scheduling);
    final program = await _sizedPlanOf(generated, loaded);
    final today = AppDateUtils.dateOnly(DateTime.now());
    final active = _programService.activeEntryFor(program, startDate: today);
    if (replaceUpcoming) await _planService.clearUpcoming(today);
    await _planService.scheduleProgram(
      program,
      active,
      from: today,
      saveActive: true,
    );
    return program;
  }

  static bool isLegacyGymProgram(WorkoutProgramEntity program) =>
      program.course == null &&
      program.isStandard &&
      !program.isCustom &&
      !program.isGenerated;

  static bool needsRealignFor({
    required WorkoutStateEntity state,
    required WorkoutProgramEntity program,
    required Map<String, dynamic> answers,
  }) {
    if (answers.isEmpty || isLoggingMode(answers)) return false;
    final wanted = WorkoutDiscipline.fromAnswers(answers);
    if (isGeneratedActive(state)) {
      final planned = WorkoutDiscipline.ofCourse(program.course);
      if (planned == null) return wanted == WorkoutDiscipline.gym;
      return planned != wanted;
    }
    return wanted == WorkoutDiscipline.gym && isLegacyGymProgram(program);
  }

  Future<bool> needsRealign() async {
    if (_building != null) return false;
    final state = await _programService.loadState();
    final activeId = state.activeProgram?.id;
    if (activeId == null) return false;
    final program = await _catalogService.programById(activeId);
    if (program == null) return false;
    return needsRealignFor(
      state: state,
      program: program,
      answers: await _answers(),
    );
  }

  Future<bool> renewIfEnded() =>
      _renewal ??= _renew().whenComplete(() => _renewal = null);

  Future<bool> _renew() async {
    final state = await _programService.loadState();
    if (!isGeneratedActive(state) || !hasEnded(state, DateTime.now())) {
      return false;
    }
    if (isLoggingMode(await _answers())) return false;
    await build();
    return true;
  }

  Future<Map<String, dynamic>> _answers() async {
    try {
      return await _answersService.loadAnswers();
    } on OnboardingAnswersException catch (_) {
      return const {};
    }
  }

  Future<WorkoutProgramEntity> _sizedPlanOf(
    WorkoutProgramEntity program,
    Map<String, dynamic> answers,
  ) async {
    if (!wantsLongPlan(answers) || program.course != null) return program;
    if (program.lengthDays == longPlanDays) return program;
    final sized = program.copyWith(
      lengthDays: longPlanDays,
      weeks: (longPlanDays / DateTime.daysPerWeek).ceil(),
    );
    await _catalogService.saveProgram(sized);
    return sized;
  }
}
