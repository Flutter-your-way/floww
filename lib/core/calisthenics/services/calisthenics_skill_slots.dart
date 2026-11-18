import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_session_row.dart';
import 'package:floww/core/calisthenics/models/cal_skill.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_screening.dart';

class CalSkillReadiness {
  const CalSkillReadiness({required this.ready, required this.missing});

  final bool ready;
  final List<String> missing;
}

class CalisthenicsSkillSlots {
  CalisthenicsSkillSlots._();

  static const int primarySlots = 2;
  static const int secondarySlots = 1;
  static const int rotationWeeks = 6;
  static const int frontLeverBandStage = 3;
  static const int muscleUpEntryStage = 1;

  static const Map<String, List<(String, double, String)>> prerequisites = {
    'SK-IH': [],
    'SK-RL': [],
    'SK-BS': [],
    'SK-FS': [('cal_test_plank', 30, '30 s plank')],
    'SK-CR': [('cal_test_plank', 30, '30 s plank')],
    'SK-HS1': [('cal_test_plank', 30, '30 s plank')],
    'SK-HS2': [('cal_test_hollow', 30, '30 s hollow hold')],
    'SK-HS3': [('cal_test_handstand', 60, '60 s chest-to-wall hold')],
    'SK-HS4': [('cal_test_handstand', 60, '60 s chest-to-wall hold')],
    'SK-EL': [('cal_test_plank', 30, '30 s plank')],
    'SK-BL': [('cal_max_pullups', 5, '5 strict pull-ups')],
    'SK-FL': [('cal_max_pullups', 5, '5 strict pull-ups')],
    'SK-FT': [('cal_test_hollow', 30, '30 s hollow hold')],
    'SK-PL': [
      ('cal_max_pushups', 20, '20 push-ups'),
      ('cal_max_dips', 10, '10 dips'),
    ],
    'SK-PP': [('cal_test_tuck_planche', 8, 'strong tuck planche (8 s)')],
    'SK-MU': [
      ('cal_max_pullups', 10, '10 strict pull-ups'),
      ('cal_max_dips', 15, '15 dips'),
    ],
    'SK-LS': [
      ('cal_test_plank', 30, '30 s plank'),
      ('cal_test_hollow', 20, '20 s hollow hold'),
    ],
    'SK-HF': [
      ('cal_max_pullups', 12, '12 strict pull-ups'),
      ('cal_max_dips', 15, '15 dips'),
    ],
    'SK-PH': [
      ('cal_test_handstand', 30, '30 s chest-to-wall handstand'),
      ('cal_test_lsit', 10, '10 s L-sit'),
    ],
    'SK-OP': [('cal_max_pushups', 25, '25 push-ups')],
    'SK-OC': [
      ('cal_max_pullups', 15, '15 strict pull-ups'),
      ('cal_test_weighted_pullup', 25, '+25% BW pull-up ×5'),
    ],
  };

  static CalSkillReadiness readinessOf(
    String skillId,
    Map<String, double> results,
  ) {
    final missing = [
      for (final (id, min, label)
          in prerequisites[skillId] ?? const <(String, double, String)>[])
        if ((results[id] ?? 0) < min) label,
    ];
    return CalSkillReadiness(ready: missing.isEmpty, missing: missing);
  }

  static bool isSlotEligible(String skillId) =>
      CalisthenicsLibrary.slotTypeOfSkill(skillId) != null;

  static int stageCapOf(String skillId, Map<String, double> results) {
    final stages = CalisthenicsLibrary.stagesOf(skillId);
    final last = stages.isEmpty ? 1 : stages.last.stage;
    if (skillId == 'SK-FL' &&
        ((results['cal_max_pullups'] ?? 0) < 8 ||
            (results['cal_test_hollow'] ?? 0) < 30)) {
      return frontLeverBandStage;
    }
    if (skillId == 'SK-MU' && (results['cal_max_pullups'] ?? 0) < 10) {
      return muscleUpEntryStage;
    }
    return last;
  }

  static int defaultStageOf(String skillId, CalLevel level) {
    final stages = CalisthenicsLibrary.stagesOf(skillId);
    if (stages.isEmpty) return 1;
    for (final stage in stages) {
      if (stage.level.isAtLeast(level)) return stage.stage;
    }
    return stages.last.stage;
  }

  static int currentStageOf(
    String skillId,
    CalisthenicsProfile profile,
    CalLevel level, {
    int? fallback,
  }) {
    final record = profile.state.stages[skillId]?.stage;
    final base = record ?? fallback ?? defaultStageOf(skillId, level);
    final shifted = base + CalisthenicsScreening.stageShiftOf(skillId, profile);
    final cap = stageCapOf(skillId, profile.latestResults);
    final access = CalisthenicsScreening.accessOf(skillId, profile);
    var stage = shifted < 1 ? 1 : shifted;
    if (stage > cap) stage = cap;
    final max = access.maxStage;
    if (max != null && stage > max) stage = max;
    return stage;
  }

  static List<CalLoadTag> tagsOf(String skillId, CalSlotType type) {
    final base = CalisthenicsLibrary.tagOfSlot(type);
    final wrist = const {'SK-PL', 'SK-PP', 'SK-EL', 'SK-CR', 'SK-FS'};
    final wristSkill =
        wrist.contains(skillId) ||
        skillId.startsWith('SK-HS') ||
        skillId == 'SK-PH';
    return [?base, if (wristSkill && base != CalLoadTag.wr) CalLoadTag.wr];
  }

  static String rowKey(int day, int index) => '$day-$index';

  static CalSlotChoice _stageChoice(
    CalSkillStage stage, {
    required List<CalLoadTag> tags,
    required bool isSwap,
    String? note,
    double volumeShare = 1,
    bool isLock = false,
  }) => CalSlotChoice(
    exerciseId: stage.exerciseId,
    name: stage.name,
    sets: stage.sets,
    min: stage.min.round(),
    max: stage.max.round(),
    unit: stage.unit,
    rest: stage.rest,
    tags: tags,
    skillId: stage.skillId,
    stage: stage.stage,
    note: note,
    isSwap: isSwap,
    volumeShare: volumeShare,
    isLock: isLock,
  );

  static CalSlotChoice _rowChoice(CalSessionRow row, {String? note}) =>
      CalSlotChoice(
        exerciseId: row.exerciseId,
        name: row.name,
        sets: row.sets,
        min: row.minValue,
        max: row.maxValue,
        unit: row.unit,
        rest: row.rest,
        tags: row.tags,
        skillId: trackOfRow(row),
        stage: CalisthenicsLibrary.exercise(row.exerciseId)?.stage,
        note: note,
        isLock: note != null,
      );

  static CalSlotChoice _defaultChoice(
    CalSessionRow row,
    CalProgram program,
    CalisthenicsProfile profile,
  ) {
    final exercise = CalisthenicsLibrary.exercise(row.exerciseId);
    final skillId = trackOfRow(row);
    if (skillId == null) return _rowChoice(row);
    if (exercise?.skillId == null) {
      final ready = readinessOf(skillId, profile.latestResults);
      final stages = CalisthenicsLibrary.stagesOf(skillId);
      final cap = stageCapOf(skillId, profile.latestResults);
      final blocked = CalisthenicsScreening.accessOf(skillId, profile).hidden;
      if (blocked || (stages.isNotEmpty && cap < stages.last.stage)) {
        return CalSlotChoice(
          exerciseId: row.exerciseId,
          name: row.name,
          sets: row.sets,
          min: row.minValue,
          max: row.maxValue,
          unit: row.unit,
          rest: row.rest,
          tags: row.tags,
          skillId: skillId,
          note: blocked
              ? CalisthenicsScreening.accessOf(skillId, profile).note
              : 'Skipped until ${ready.missing.isEmpty ? 'the prerequisites are met' : ready.missing.join(' and ')}.',
          isDropped: true,
          isLock: true,
        );
      }
      final record = profile.state.stages[skillId]?.stage;
      if (record != null) {
        final stage = CalisthenicsLibrary.stageOf(
          skillId,
          currentStageOf(skillId, profile, program.level),
        );
        if (stage != null) {
          return _stageChoice(
            stage,
            tags: row.tags,
            isSwap: true,
            note:
                'Your current ${CalisthenicsLibrary.skill(skillId)?.name ?? ''} '
                'stage.',
          );
        }
      }
      return _rowChoice(row);
    }
    var trackId = skillId;
    final access = CalisthenicsScreening.accessOf(skillId, profile);
    if (access.hidden) {
      return CalSlotChoice(
        exerciseId: row.exerciseId,
        name: row.name,
        sets: row.sets,
        min: row.minValue,
        max: row.maxValue,
        unit: row.unit,
        rest: row.rest,
        tags: row.tags,
        skillId: skillId,
        note: access.note,
        isDropped: true,
        isLock: true,
      );
    }
    final replacement = access.replacementId;
    if (replacement != null) {
      final swap = CalisthenicsLibrary.exercise(replacement);
      if (swap != null) {
        final stage = CalisthenicsLibrary.stageOfExercise(replacement);
        return stage != null
            ? _stageChoice(
                stage,
                tags: const [],
                isSwap: true,
                note: access.note,
                isLock: true,
              )
            : CalSlotChoice(
                exerciseId: swap.id,
                name: swap.name,
                sets: row.sets,
                min: row.minValue,
                max: row.maxValue,
                unit: row.unit,
                rest: row.rest,
                tags: const [],
                note: access.note,
                isSwap: true,
                isLock: true,
              );
      }
    }
    final redirect = access.redirectSkillId;
    if (redirect != null) trackId = redirect;
    final rowStage = exercise?.stage;
    final hasRecord = profile.state.stages.containsKey(trackId);
    final limited = access.maxStage != null;
    final capLimited =
        rowStage != null &&
        rowStage > stageCapOf(trackId, profile.latestResults);
    final painShift = CalisthenicsScreening.stageShiftOf(trackId, profile) != 0;
    if (!hasRecord &&
        !limited &&
        !capLimited &&
        !painShift &&
        redirect == null) {
      return _rowChoice(row, note: access.note);
    }
    final stageNumber = currentStageOf(
      trackId,
      profile,
      program.level,
      fallback: redirect == null ? rowStage : null,
    );
    final stage = CalisthenicsLibrary.stageOf(trackId, stageNumber);
    if (stage == null) return _rowChoice(row, note: access.note);
    if (stage.exerciseId == row.exerciseId) {
      return _rowChoice(row, note: access.note);
    }
    return _stageChoice(
      stage,
      tags: row.tags,
      isSwap: true,
      isLock: access.note != null,
      note:
          access.note ??
          'Your current ${CalisthenicsLibrary.skill(trackId)?.name ?? ''} stage.',
      volumeShare: access.volumeShare,
    );
  }

  static Map<String, CalSlotChoice> planWeek(
    CalProgram program,
    int week,
    CalisthenicsProfile profile,
  ) {
    final days = CalisthenicsLibrary.trainingDaysOf(program.id)
      ..sort((a, b) => a.weekday.compareTo(b.weekday));
    final choices = <String, CalSlotChoice>{};
    final slotKeys = <String>[];
    final rowsByKey = <String, CalSessionRow>{};
    final weekdayOf = <int, int>{
      for (final day in days) day.index: day.weekday,
    };
    for (final day in days) {
      final rows = CalisthenicsLibrary.rowsOf(program.id, day.index, week);
      for (var index = 0; index < rows.length; index++) {
        final row = rows[index];
        if (!row.isSkillSlot && row.block != CalBlock.skill) continue;
        final key = rowKey(day.index, index);
        rowsByKey[key] = row;
        choices[key] = _defaultChoice(row, program, profile);
        if (row.isSkillSlot) slotKeys.add(key);
      }
    }

    final caps = CalisthenicsLibrary.capsOf(program.level);
    final ordered = ((week - 1) ~/ rotationWeeks).isEven
        ? slotKeys
        : slotKeys.reversed.toList();
    final goals = <(String, int)>[
      if (profile.activePrimary case final primary?) (primary, primarySlots),
      if (profile.activeSecondary case final secondary?)
        (secondary, secondarySlots),
    ];
    final taken = <String>{};
    for (final (skillId, count) in goals) {
      final type = CalisthenicsLibrary.slotTypeOfSkill(skillId);
      if (type == null) continue;
      if (!readinessOf(skillId, profile.latestResults).ready) continue;
      final access = CalisthenicsScreening.accessOf(skillId, profile);
      if (access.hidden) continue;
      final trackId = access.redirectSkillId ?? skillId;
      int? weekStage;
      for (final key in slotKeys) {
        final rowExercise = CalisthenicsLibrary.exercise(
          rowsByKey[key]!.exerciseId,
        );
        if (rowExercise?.skillId == trackId) {
          weekStage = rowExercise?.stage;
          break;
        }
      }
      final stage = CalisthenicsLibrary.stageOf(
        trackId,
        currentStageOf(trackId, profile, program.level, fallback: weekStage),
      );
      if (stage == null) continue;
      final days = <int>{};
      var placed = 0;
      for (final key in ordered) {
        if (placed >= count) break;
        final current = choices[key]!;
        if (taken.contains(key) || current.skillId != trackId) continue;
        if (current.isDropped) continue;
        taken.add(key);
        days.add(_dayOf(key));
        placed++;
      }
      for (final key in ordered) {
        if (placed >= count) break;
        if (taken.contains(key) || days.contains(_dayOf(key))) continue;
        final row = rowsByKey[key]!;
        if (CalSlotType.ofSlot(row.slot) != type) continue;
        final choice = _stageChoice(
          stage,
          tags: tagsOf(skillId, type),
          isSwap: true,
          note: skillId == profile.activePrimary
              ? 'Primary skill slot.'
              : 'Secondary skill slot.',
          volumeShare: access.volumeShare,
        );
        final previous = choices[key]!;
        choices[key] = choice;
        if (_withinCaps(choices, weekdayOf, caps)) {
          taken.add(key);
          days.add(_dayOf(key));
          placed++;
        } else {
          choices[key] = previous;
        }
      }
    }
    return choices;
  }

  static int _dayOf(String key) => int.parse(key.split('-').first);

  static String? trackOfRow(CalSessionRow row) {
    final exercise = CalisthenicsLibrary.exercise(row.exerciseId);
    if (exercise?.skillId != null) return exercise!.skillId;
    final match = _trackInNote.firstMatch(row.note);
    final id = match?.group(0);
    if (id != null && CalisthenicsLibrary.skill(id) != null) return id;
    final name = row.name.toLowerCase();
    for (final entry in _trackWords.entries) {
      if (name.contains(entry.key)) return entry.value;
    }
    return null;
  }

  static const Map<String, String> _trackWords = {
    'front lever': 'SK-FL',
    'back lever': 'SK-BL',
    'planche push-up': 'SK-PP',
    'planche': 'SK-PL',
    'muscle-up': 'SK-MU',
    'human flag': 'SK-HF',
    'human-flag': 'SK-HF',
    'freestanding handstand': 'SK-HS4',
    'handstand': 'SK-HS3',
    'l-sit': 'SK-LS',
    'support hold': 'SK-LS',
  };

  static final RegExp _trackInNote = RegExp(r'SK-[A-Z0-9]+');

  static bool _withinCaps(
    Map<String, CalSlotChoice> choices,
    Map<int, int> weekdayOf,
    CalLevelCaps caps,
  ) {
    final tagDays = <CalLoadTag, Set<int>>{};
    final straightArm = <int, int>{};
    final saSkills = <int, Set<String>>{};
    for (final entry in choices.entries) {
      final choice = entry.value;
      if (choice.isDropped) continue;
      final day = int.parse(entry.key.split('-').first);
      final weekday = weekdayOf[day] ?? day;
      for (final tag in choice.tags) {
        tagDays.putIfAbsent(tag, () => {}).add(weekday);
      }
      if (choice.tags.contains(CalLoadTag.sa)) {
        final skills = saSkills.putIfAbsent(weekday, () => {});
        if (skills.add(choice.skillId ?? choice.exerciseId)) {
          straightArm[weekday] = (straightArm[weekday] ?? 0) + 1;
        }
      }
    }
    for (final entry in tagDays.entries) {
      if (!entry.key.isCapped) continue;
      if (entry.value.length > caps.daysFor(entry.key)) return false;
      if (entry.key.blocksConsecutiveDays && _hasConsecutive(entry.value)) {
        return false;
      }
    }
    for (final count in straightArm.values) {
      if (count > caps.straightArmPerDay) return false;
    }
    for (final entry in saSkills.entries) {
      final next = saSkills[entry.key + 1];
      if (next == null) continue;
      for (final skill in entry.value) {
        if (skill.startsWith('SK-') && next.contains(skill)) return false;
      }
    }
    return true;
  }

  static bool _hasConsecutive(Set<int> weekdays) {
    for (final day in weekdays) {
      if (weekdays.contains(day + 1)) return true;
    }
    return weekdays.contains(DateTime.sunday) &&
        weekdays.contains(DateTime.monday);
  }
}
