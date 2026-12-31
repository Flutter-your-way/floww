import 'package:flutter/foundation.dart';

import 'package:floww/core/training_content/providers/live_content_mixin.dart';
import 'package:floww/core/calisthenics/models/cal_gate.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/data/generated/cal_gates_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_reference_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_skill_rules_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_skills_data.dart';
import 'package:floww/core/calisthenics/models/cal_guide.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_skill.dart';
import 'package:floww/core/calisthenics/models/cal_user_state.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_course_service.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library_presenter.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_screening.dart';
import 'package:floww/core/calisthenics/services/calisthenics_skill_slots.dart';
import 'package:floww/core/calisthenics/services/calisthenics_state_service.dart';
import 'package:floww/core/workout/services/workout_firestore.dart';

class CalHubArgs {
  const CalHubArgs({this.courseId, this.section});

  final String? courseId;
  final CalHubSection? section;
}

class CalisthenicsHubViewModel extends ChangeNotifier with LiveContentMixin {
  CalisthenicsHubViewModel(
    this._args, {
    CalisthenicsCourseService? courseService,
    CalisthenicsStateService? stateService,
  }) : _courseService = courseService ?? CalisthenicsCourseService(),
       _stateService = stateService ?? CalisthenicsStateService() {
    watchContent();
    _load();
  }

  final CalHubArgs _args;
  final CalisthenicsCourseService _courseService;
  final CalisthenicsStateService _stateService;

  CalisthenicsProfile _profile = CalisthenicsProfile.standard;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _disposed = false;
  String? _errorMessage;
  final Map<String, bool> _screenDraft = {};
  final Map<String, double> _gateDraft = {};
  final Map<String, Map<int, double>> _readinessDraft = {};
  CalPathwayDecision? _decision;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  CalHubSection? get initialSection => _args.section;

  CalisthenicsProfile get profile => _profile;

  CalPathwayDecision? get decision => _decision;

  CalProgram get program {
    final course = CalisthenicsLibrary.programOfCourse(_args.courseId);
    return course ?? CalisthenicsPlacement.programOfProfile(_profile);
  }

  CalLevel get level => program.level;

  Future<void> _load() async {
    _profile = await _courseService.loadProfile();
    _isLoading = false;
    _notify();
  }

  Future<void> reload() async {
    _profile = await _courseService.loadProfile();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  String get title => 'Calisthenics';

  CalLibraryOverview get overview => CalisthenicsLibraryPresenter.overviewOf(
    program,
    _profile,
    date: DateTime.now(),
  );

  static const String placementLabel = 'Your level test places you at';

  CalLevel get _placed => CalisthenicsPlacement.levelOfProfile(_profile);

  String get placementLevel => _placed.standing;

  String get placementProgram {
    return CalisthenicsCopy.programName(
      CalisthenicsPlacement.programFor(_placed),
    );
  }

  List<String> get gateRules => [
    for (final rule in CalGatesData.rules) CalisthenicsCopy.readable(rule),
  ];

  List<String> get skillChoice => [
    for (final line in CalReferenceData.skillChoice)
      CalisthenicsCopy.readable(line),
  ];

  List<String> get priorityModel => [
    for (final line in CalSkillRulesData.priorityModel)
      CalisthenicsCopy.readable(line),
  ];

  String get skillsFootnote =>
      CalisthenicsCopy.readable(CalSkillsData.footnote);

  String get screeningIntro =>
      'Coaching guidance, not medical advice. Passing a level test never '
      'overrides a failed body check. Redo your body check every 8 weeks, '
      'after any injury, and before starting a new high-risk skill.';

  List<CalSkillCardItem> get skills => [
    for (final skill in CalisthenicsLibrary.skills) _skillCardOf(skill),
  ];

  CalSkillCardItem _skillCardOf(CalSkill skill) {
    final access = CalisthenicsScreening.accessOf(skill.id, _profile);
    final readiness = CalisthenicsSkillSlots.readinessOf(
      skill.id,
      _profile.latestResults,
    );
    final stage = CalisthenicsSkillSlots.currentStageOf(
      skill.id,
      _profile,
      level,
    );
    final eligible = CalisthenicsSkillSlots.isSlotEligible(skill.id);
    final status = access.hidden
        ? 'Locked: ${CalisthenicsCopy.readable(access.blockers.join(', '))}'
        : !readiness.ready
        ? 'Build first: ${CalisthenicsCopy.readable(readiness.missing.join(', '))}'
        : access.isLimited
        ? 'Limited: ${CalisthenicsCopy.readable(access.blockers.join(', '))}'
        : eligible
        ? 'Ready'
        : 'Practice via stages';
    return CalSkillCardItem(
      id: skill.id,
      name: skill.name,
      tierLabel: 'Tier ${skill.tier}/10',
      levels: CalisthenicsCopy.readable(skill.levelsCovered),
      stageLabel: 'Stage $stage of ${skill.stageCount}',
      statusLabel: status,
      isLocked: access.hidden,
      isReady: readiness.ready && !access.hidden,
      isPrimary: _profile.activePrimary == skill.id,
      isSecondary: _profile.activeSecondary == skill.id,
      canBeGoal: eligible && !access.hidden,
    );
  }

  CalSkill? skillOf(String id) => CalisthenicsLibrary.skill(id);

  CalSkillCardItem? skillCardOf(String id) {
    final skill = CalisthenicsLibrary.skill(id);
    return skill == null ? null : _skillCardOf(skill);
  }

  List<CalStageItem> stagesOf(String skillId) {
    final current = CalisthenicsSkillSlots.currentStageOf(
      skillId,
      _profile,
      level,
    );
    final access = CalisthenicsScreening.accessOf(skillId, _profile);
    final cap = CalisthenicsSkillSlots.stageCapOf(
      skillId,
      _profile.latestResults,
    );
    return [
      for (final stage in CalisthenicsLibrary.stagesOf(skillId))
        CalStageItem(
          exerciseId: stage.exerciseId,
          title: '${stage.stage} · ${stage.name}',
          levelLabel: CalisthenicsCopy.levelName(stage.level),
          prescription:
              '${stage.prescription} · rest ${stage.rest} s · '
              '${stage.perWeek}×/week',
          advanceWhen: CalisthenicsCopy.readable(stage.advanceWhen),
          cues: CalisthenicsCopy.readable(stage.cues),
          errors: CalisthenicsCopy.readable(stage.errors),
          isCurrent: stage.stage == current,
          isLocked:
              access.hidden ||
              stage.stage > cap ||
              (access.maxStage != null && stage.stage > access.maxStage!),
        ),
    ];
  }

  String? lockNoteOf(String skillId) {
    final note = CalisthenicsScreening.accessOf(skillId, _profile).note;
    return note == null ? null : CalisthenicsCopy.readable(note);
  }

  List<String> missingOf(String skillId) => [
    for (final item in CalisthenicsSkillSlots.readinessOf(
      skillId,
      _profile.latestResults,
    ).missing)
      CalisthenicsCopy.readable(item),
  ];

  String slotNoteOf(String skillId) {
    final type = CalisthenicsLibrary.slotTypeOfSkill(skillId);
    if (type == null) {
      return 'This skill has no fixed spot in your programs: practise its '
          'steps as maintenance.';
    }
    final rule = CalisthenicsLibrary.slotRuleOf(type);
    return CalisthenicsCopy.readable(
      '${type.label} slot · ${rule?.swapRule ?? ''} ${rule?.notes ?? ''}'
          .trim(),
    );
  }

  CalGuide? guideOf(String skillId) => CalisthenicsLibrary.guideOf(skillId);

  double? readinessValueOf(String skillId, int index) =>
      _readinessDraft[skillId]?[index];

  void setReadiness(String skillId, int index, double value) {
    (_readinessDraft[skillId] ??= {})[index] = value;
    _notify();
  }

  String readinessVerdictOf(String skillId) {
    final guide = guideOf(skillId);
    final draft = _readinessDraft[skillId] ?? const {};
    if (guide == null || draft.isEmpty) return 'Enter your results';
    var passed = 0;
    for (var index = 0; index < guide.readiness.length; index++) {
      final value = draft[index];
      if (value != null && value >= guide.readiness[index].minimum) passed++;
    }
    return passed >= CalGuide.readinessShare * guide.readiness.length
        ? 'Ready: start at the stage matching your best hold below'
        : 'Build the Not-yet items first (see Support Strength)';
  }

  Future<void> setGoal(String skillId, {required bool primary}) async {
    final state = _profile.state;
    var nextPrimary = _profile.activePrimary;
    var nextSecondary = _profile.activeSecondary;
    if (primary) {
      if (nextSecondary == skillId) nextSecondary = nextPrimary;
      nextPrimary = skillId;
    } else {
      if (nextPrimary == skillId) return;
      nextSecondary = nextSecondary == skillId ? null : skillId;
    }
    await _save(
      CalUserState(
        programId: state.programId,
        addOnId: state.addOnId,
        queuedProgramId: state.queuedProgramId,
        startWeek: state.startWeek,
        startedOn: state.startedOn,
        screens: state.screens,
        stages: state.stages,
        primarySkill: nextPrimary,
        secondarySkill: nextSecondary,
        hasSkillGoals: true,
        retest: state.retest,
        retestOn: state.retestOn,
        pathwayNote: state.pathwayNote,
        blockStart: DateTime.now(),
      ),
    );
  }

  Future<void> setStage(String skillId, int stage) => _save(
    _profile.state.copyWith(
      stages: {
        ..._profile.state.stages,
        skillId: CalStageRecord(stage: stage, updatedAt: DateTime.now()),
      },
    ),
  );

  List<CalScreenItem> get screens {
    final now = DateTime.now();
    return [
      for (final screen in CalisthenicsLibrary.screens)
        CalScreenItem(
          id: screen.id,
          title: screen.name,
          how: CalisthenicsCopy.readable(screen.how),
          pass: CalisthenicsCopy.readable(screen.pass),
          onFail: CalisthenicsCopy.readable(screen.onFail),
          locks: CalisthenicsCopy.readable(screen.locks),
          retest: CalisthenicsCopy.readable(screen.retest),
          passed:
              _screenDraft[screen.id] ??
              switch (CalisthenicsScreening.statusOf(screen.id, _profile)) {
                CalScreenStatus.passed => true,
                CalScreenStatus.failed => false,
                CalScreenStatus.pending => null,
              },
          isDue: CalisthenicsScreening.isDue(screen, _profile, now),
        ),
    ];
  }

  void setScreen(String id, bool passed) {
    _screenDraft[id] = passed;
    _notify();
  }

  bool get hasScreenChanges => _screenDraft.isNotEmpty;

  Future<bool> saveScreens() async {
    if (_screenDraft.isEmpty) return true;
    final now = DateTime.now();
    final saved = await _save(
      _profile.state.copyWith(
        screens: {
          ..._profile.state.screens,
          for (final entry in _screenDraft.entries)
            entry.key: CalScreenResult(passed: entry.value, date: now),
        },
      ),
    );
    if (saved) _screenDraft.clear();
    _notify();
    return saved;
  }

  bool get needsPlacement => CalisthenicsPlacement.needsPlacement(_profile);

  CalLevel? get retestLevel => needsPlacement
      ? CalisthenicsPlacement.placementLevels(_profile).last
      : level.next ?? level;

  List<CalGate> get _testGates {
    if (!needsPlacement) {
      return CalisthenicsPlacement.gatesOf(retestLevel ?? level);
    }
    final seen = <String>{};
    return [
      for (final tier in CalisthenicsPlacement.placementLevels(_profile))
        for (final gate in CalisthenicsPlacement.gatesOf(tier))
          if (seen.add(gate.id)) gate,
    ];
  }

  List<CalGateInputItem> get retestGates {
    final target = retestLevel ?? level;
    final results = needsPlacement
        ? const <String, double>{}
        : _profile.latestResults;
    return [
      for (final gate in _testGates)
        CalGateInputItem(
          id: gate.id,
          name: gate.name,
          unit: gate.unit,
          max: gate.max,
          gate: gate.gates[target] ?? gate.gates[level] ?? 0,
          value: _gateDraft[gate.id] ?? results[gate.id] ?? 0,
        ),
      if (target == CalLevel.bg && _profile.usesAltGates)
        for (final alt in CalisthenicsPlacement.altGates)
          CalGateInputItem(
            id: alt.id,
            name: '${alt.name} (alternative test)',
            unit: alt.unit,
            max: alt.max,
            gate: alt.minimum,
            value: _gateDraft[alt.id] ?? results[alt.id] ?? 0,
          ),
    ];
  }

  List<String> get retestTargets => [
    for (final gate in retestGates)
      '${gate.name}: ${_amountOf(gate.gate, gate.unit)} · '
          '${gate.value > 0 ? 'you: ${_amountOf(gate.value, gate.unit)}${gate.passes ? ' ✓' : ''}' : 'not tested yet'}',
  ];

  List<String> get placementScreens => [
    for (final id in CalisthenicsScreening.placementScreensOf(_profile))
      '$id ${CalisthenicsLibrary.screen(id)?.name ?? ''}'.trim(),
  ];

  List<String> get testRules => [
    if (needsPlacement && placementScreens.isNotEmpty)
      'Run these checks first, for the joints you mentioned: '
          '${placementScreens.join(', ')}.',
    for (final rule in gateRules)
      if (!rule.startsWith(_workbookNotePrefix)) rule,
  ];

  static const String _workbookNotePrefix = 'Note';

  static String _amountOf(double value, String unit) {
    final number = value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(1);
    if (unit.isEmpty) return number;
    final single = value == 1 && unit.length > 1 && unit.endsWith('s');
    return '$number ${single ? unit.substring(0, unit.length - 1) : unit}';
  }

  String get retestTitle {
    if (needsPlacement) return 'Placement & calibration';
    final target = retestLevel;
    final name = CalisthenicsLibrary.targetNameOf(level);
    return target == null || target == level || name == null
        ? 'Redo your ${level.standing} level test'
        : 'Level test to reach $name';
  }

  String get retestSummary {
    final target = retestLevel ?? level;
    final results = {..._profile.latestResults, ..._gateDraft};
    final score = CalisthenicsPlacement.scoreOf(
      target,
      results,
      useAlt: _profile.usesAltGates,
    );
    return '${score.passed} of ${score.counted} passed · '
        '${score.needed} needed (80%)';
  }

  void setGate(String id, double value) {
    _gateDraft[id] = value;
    _decision = null;
    _notify();
  }

  CalPathwayDecision previewDecision() {
    if (needsPlacement) {
      return CalisthenicsPathways.placementOf({
        ..._gateDraft,
      }, useAlt: _profile.usesAltGates);
    }
    final results = {..._profile.latestResults, ..._gateDraft};
    return CalisthenicsPathways.afterRetest(
      program.id,
      results,
      useAlt: _profile.usesAltGates,
      queuedProgramId: _profile.state.queuedProgramId,
    );
  }

  Future<CalPathwayDecision?> submitRetest() async {
    final decision = previewDecision();
    final state = _profile.state;
    final now = DateTime.now();
    final rotate = decision.rotatesSkills && _profile.activeSecondary != null;
    final next = CalUserState(
      programId: decision.programId,
      addOnId: decision.addOnId,
      queuedProgramId: decision.queuedProgramId,
      startWeek: decision.startWeek,
      startedOn: now,
      screens: state.screens,
      stages: state.stages,
      primarySkill: rotate ? _profile.activeSecondary : _profile.activePrimary,
      secondarySkill: rotate
          ? _profile.activePrimary
          : _profile.activeSecondary,
      hasSkillGoals: state.hasSkillGoals || rotate,
      retest: {...state.retest, ..._gateDraft},
      retestOn: now,
      pathwayNote: '${decision.title}. ${decision.message}'.trim(),
      blockStart: rotate ? now : state.blockStart,
    );
    final saved = await _save(next);
    if (!saved) return null;
    _gateDraft.clear();
    _decision = decision;
    _notify();
    return decision;
  }

  Future<bool> _save(CalUserState state) async {
    _isSaving = true;
    _errorMessage = null;
    _notify();
    try {
      await _stateService.save(state);
      _profile = _profile.copyWith(state: state);
      return true;
    } on WorkoutException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  List<CalLevelGroupItem> get levels {
    final current = program.id;
    return [
      for (final catalogue in CalReferenceData.catalogues)
        CalLevelGroupItem(
          title: CalisthenicsCopy.readable(catalogue.title),
          intro: CalisthenicsCopy.readable(catalogue.intro),
          gatesLine: CalisthenicsCopy.readable(catalogue.gatesLine),
          isYourLevel: catalogue.level == level.code,
          programs: [
            for (final id in catalogue.programIds)
              if (CalisthenicsLibrary.program(id) case final item?)
                CalProgramCardItem(
                  id: item.id,
                  courseId: item.courseId,
                  title: CalisthenicsCopy.programName(item),
                  tagline: CalisthenicsCopy.readable(item.tagline),
                  meta:
                      '${item.weeks} wk · ${item.sessionsPerWeek}×/wk · '
                      '${item.sessionLength} · ${item.split}',
                  entry: CalisthenicsCopy.readable(item.entry),
                  exit: CalisthenicsCopy.readable(item.exit),
                  isCurrent: item.id == current,
                  isAddOn: item.isAddOn,
                ),
          ],
        ),
    ];
  }

  List<CalLadderItem> get ladders =>
      CalisthenicsLibraryPresenter.laddersOf(level);

  List<CalInfoRowItem> get conditioning => [
    for (final item in CalisthenicsLibrary.aerobic)
      CalInfoRowItem(
        title: 'Zone-2 · ${CalisthenicsCopy.readable(item.level)}',
        lines: [
          CalisthenicsCopy.readable(item.zoneTwo),
          if (item.intervals != 'None')
            'Intervals: ${CalisthenicsCopy.readable(item.intervals)}',
          CalisthenicsCopy.readable(item.notes),
        ],
      ),
    for (final item in CalisthenicsLibrary.mobility)
      CalInfoRowItem(
        title: item.need,
        lines: [
          'Target: ${CalisthenicsCopy.readable(item.target)}',
          'Test: ${CalisthenicsCopy.readable(item.test)}',
          'Drills: ${CalisthenicsCopy.readable(item.drills)}',
        ],
      ),
  ];

  List<CalInfoRowItem> get adaptations => [
    for (final item in CalisthenicsLibrary.adaptations)
      CalInfoRowItem(
        title: CalisthenicsCopy.readable(item.situation),
        lines: [
          CalisthenicsCopy.readable(item.adaptation),
          if (item.altGate.isNotEmpty && item.altGate != 'n/a')
            CalisthenicsCopy.readable(item.altGate),
        ],
      ),
  ];

  List<CalInfoRowItem> get pathway => [
    for (final step in CalReferenceData.pathway)
      CalInfoRowItem(
        title:
            'Step ${step.step} · ${CalisthenicsCopy.readable(step.condition)}',
        lines: [
          CalisthenicsCopy.readable(
            'Run ${step.run}${step.runWith == '—' ? '' : ' with ${step.runWith}'}',
          ),
          CalisthenicsCopy.readable(step.next),
        ],
      ),
    for (final move in CalReferenceData.levelMoves)
      CalInfoRowItem(
        title: CalisthenicsCopy.readable('${move.from} → ${move.to}'),
        lines: [
          CalisthenicsCopy.readable(move.weeks),
          'Missed a test: ${CalisthenicsCopy.readable(move.ifMissed)}',
          CalisthenicsCopy.readable(move.skillNote),
        ],
      ),
  ];
}

class CalSkillArgs {
  const CalSkillArgs({required this.skillId, this.courseId});

  final String skillId;
  final String? courseId;
}
