import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/calisthenics/data/calisthenics_images_data.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_skill.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/workout/models/program_artwork.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';

class WorkoutHeroPresenter {
  WorkoutHeroPresenter._();

  static const String levelRailId = 'levels';
  static const String goalRailId = 'goals';
  static const String skillRailId = 'skills';
  static const String challengeRailId = 'challenges';
  static const String programRailId = 'programs';

  static const Map<String, String> _unlockTitles = {
    'UB-02': 'Unlock Your First Push-up',
    'UB-03': 'Unlock Your First Pull-up',
  };

  static const List<ProgramLevel> _gymLevels = [
    ProgramLevel.allLevels,
    ProgramLevel.beginner,
    ProgramLevel.intermediate,
    ProgramLevel.advanced,
  ];

  static const int _easyTierMax = 2;
  static const int _moderateTierMax = 4;
  static const int _difficultTierMax = 7;
  static const int _minGoals = 2;

  static List<WorkoutHeroRailItem> railsOf({
    required WorkoutDiscipline discipline,
    required List<WorkoutProgramEntity> programs,
    required List<WorkoutProgramEntity> challenges,
    required Set<String> doneChallengeIds,
    required String? activeProgramId,
    required CalLevel? calLevel,
    required ProgramLevel? gymLevel,
    required bool isUnlocked,
  }) {
    final challengeRail = _challengeRail(challenges, doneChallengeIds);
    final rails = switch (discipline) {
      WorkoutDiscipline.calisthenics => [
        _calLevelRail(programs, calLevel),
        _calSkillRail(programs, activeProgramId),
      ],
      WorkoutDiscipline.gym => [
        _goalRail(programs, isUnlocked),
        _gymLevelRail(programs, gymLevel),
      ],
      WorkoutDiscipline.yoga => [_programRail(programs, activeProgramId)],
    };
    return [
      for (final rail in [...rails, challengeRail])
        if (rail != null && rail.cards.isNotEmpty) rail,
    ];
  }

  static String levelNameOf(CalLevel level) =>
      level.title.replaceAll(' → ', ' to ');

  static String calProgramNameOf(CalProgram program) =>
      _unlockTitles[program.id] ?? program.name;

  static String difficultyOf(int bolts) => switch (bolts) {
    <= 1 => 'Easy',
    2 => 'Moderate',
    _ => 'Difficult',
  };

  static int _boltsOfCalLevel(CalLevel level) => switch (level) {
    CalLevel.ub || CalLevel.bg => 1,
    CalLevel.bi => 2,
    CalLevel.ia || CalLevel.ad => WorkoutHeroCardItem.maxBolts,
  };

  static int _boltsOfGymLevel(ProgramLevel level) => switch (level) {
    ProgramLevel.beginner => 1,
    ProgramLevel.intermediate => 2,
    ProgramLevel.advanced => WorkoutHeroCardItem.maxBolts,
    _ => 0,
  };

  static (String, int) _skillDifficultyOf(CalSkill skill) {
    if (skill.tier <= _easyTierMax) return ('Easy', 1);
    if (skill.tier <= _moderateTierMax) return ('Moderate', 2);
    if (skill.tier <= _difficultTierMax) {
      return ('Difficult', WorkoutHeroCardItem.maxBolts);
    }
    return ('Elite', WorkoutHeroCardItem.maxBolts);
  }

  static bool _isAvailable(List<WorkoutProgramEntity> programs, String id) =>
      programs.any((program) => program.id == id);

  static WorkoutHeroRailItem _calLevelRail(
    List<WorkoutProgramEntity> programs,
    CalLevel? current,
  ) {
    return WorkoutHeroRailItem(
      id: levelRailId,
      title: 'Choose your level',
      subtitle: 'Five levels, from your first plank to advanced skills.',
      cards: [
        for (final level in CalLevel.values)
          if (_isAvailable(
            programs,
            CalisthenicsLibrary.startProgramOf(level).courseId,
          ))
            WorkoutHeroCardItem(
              id: CalisthenicsLibrary.startProgramOf(level).courseId,
              target: WorkoutHeroTarget.program,
              title: levelNameOf(level),
              eyebrow: 'Level ${level.order}',
              bolts: _boltsOfCalLevel(level),
              subtitle: CalisthenicsLibrary.startProgramOf(level).name,
              metaLabel: _calMetaOf(CalisthenicsLibrary.startProgramOf(level)),
              imageUrl: ProgramArtwork.ofCalLevel(level),
              badgeLabel: level == current ? 'Your level' : null,
              isCurrent: level == current,
            ),
      ],
    );
  }

  static String _calMetaOf(CalProgram program) =>
      '${program.sessionsPerWeek}x / week · ${program.weeks} weeks';

  static List<CalProgram> get _unlockPrograms => [
    for (final program in CalisthenicsLibrary.programs)
      if (!program.isAddOn &&
          CalisthenicsLibrary.startProgramOf(program.level).id != program.id)
        program,
  ];

  static WorkoutHeroRailItem _calSkillRail(
    List<WorkoutProgramEntity> programs,
    String? activeProgramId,
  ) {
    final skills = [...CalisthenicsLibrary.skills]
      ..sort((a, b) => a.tier.compareTo(b.tier));
    return WorkoutHeroRailItem(
      id: skillRailId,
      title: 'Choose the skill you want to master',
      subtitle: 'Step-by-step ladders. WAVE checks you are ready first.',
      cards: [
        for (final program in _unlockPrograms)
          if (_isAvailable(programs, program.courseId))
            WorkoutHeroCardItem(
              id: program.courseId,
              target: WorkoutHeroTarget.program,
              title: calProgramNameOf(program),
              eyebrow: 'Easy',
              bolts: 1,
              subtitle: program.goal,
              metaLabel: _calMetaOf(program),
              imageUrl: ProgramArtwork.ofCalLevel(program.level),
              badgeLabel: program.courseId == activeProgramId ? 'Active' : null,
              isCurrent: program.courseId == activeProgramId,
            ),
        for (final skill in skills) _skillCardOf(skill),
      ],
    );
  }

  static WorkoutHeroCardItem _skillCardOf(CalSkill skill) {
    final stages = CalisthenicsLibrary.stagesOf(skill.id);
    final (label, bolts) = _skillDifficultyOf(skill);
    return WorkoutHeroCardItem(
      id: skill.id,
      target: WorkoutHeroTarget.skill,
      title: skill.name,
      eyebrow: label,
      bolts: bolts,
      subtitle: skill.timeToMaster.isEmpty
          ? null
          : 'Time to master: ${skill.timeToMaster}',
      metaLabel: '${skill.stageCount} steps',
      imageUrl: stages.isEmpty
          ? null
          : CalisthenicsImagesData.of(stages.last.exerciseId),
    );
  }

  static WorkoutHeroRailItem? _goalRail(
    List<WorkoutProgramEntity> programs,
    bool isUnlocked,
  ) {
    final cards = [
      for (final goal in ProgramGoal.values)
        if (programs.any(
          (program) => program.goal == goal && !program.isCustom,
        ))
          WorkoutHeroCardItem(
            id: goal.id,
            target: WorkoutHeroTarget.goal,
            title: goal.headline,
            subtitle: goal.tagline,
            metaLabel: _programCountOf(
              programs.where(
                (program) => program.goal == goal && !program.isCustom,
              ),
            ),
            imageUrl: ProgramArtwork.ofGoal(goal),
            isLocked: goal.isPremium && !isUnlocked,
          ),
    ];
    if (cards.length < _minGoals) return null;
    return WorkoutHeroRailItem(
      id: goalRailId,
      title: 'Choose your goal',
      cards: cards,
    );
  }

  static String _programCountOf(Iterable<WorkoutProgramEntity> programs) {
    final count = programs.length;
    return '$count ${count == 1 ? 'program' : 'programs'}';
  }

  static WorkoutHeroRailItem _gymLevelRail(
    List<WorkoutProgramEntity> programs,
    ProgramLevel? current,
  ) {
    return WorkoutHeroRailItem(
      id: levelRailId,
      title: 'Choose your level',
      style: WorkoutHeroRailStyle.wide,
      cards: [
        for (final level in _gymLevels)
          if (level == ProgramLevel.allLevels ||
              programs.any(
                (program) => ProgramLevel.fromLabel(program.level) == level,
              ))
            WorkoutHeroCardItem(
              id: level.name,
              target: WorkoutHeroTarget.level,
              title: level.label,
              eyebrow: level == ProgramLevel.allLevels
                  ? null
                  : difficultyOf(_boltsOfGymLevel(level)),
              bolts: _boltsOfGymLevel(level),
              metaLabel: level == ProgramLevel.allLevels
                  ? _programCountOf(programs.where((p) => p.isStandard))
                  : _programCountOf(
                      programs.where(
                        (program) =>
                            ProgramLevel.fromLabel(program.level) == level,
                      ),
                    ),
              imageUrl: ProgramArtwork.ofLevel(level),
              badgeLabel: level == current ? 'Your level' : null,
              isCurrent: level == current,
            ),
      ],
    );
  }

  static WorkoutHeroRailItem _programRail(
    List<WorkoutProgramEntity> programs,
    String? activeProgramId,
  ) {
    return WorkoutHeroRailItem(
      id: programRailId,
      title: 'Courses and classes',
      cards: [
        for (final program in programs)
          if (!program.isCustom && !program.isChallenge)
            WorkoutHeroCardItem(
              id: program.id,
              target: WorkoutHeroTarget.program,
              title: program.name,
              eyebrow: program.level,
              subtitle: program.description,
              metaLabel:
                  '${program.sessionsPerWeek}x / week · '
                  '~${program.averageMinutes} min',
              imageUrl: ProgramArtwork.of(program),
              badgeLabel: program.id == activeProgramId ? 'Active' : null,
              isCurrent: program.id == activeProgramId,
            ),
      ],
    );
  }

  static WorkoutHeroRailItem _challengeRail(
    List<WorkoutProgramEntity> challenges,
    Set<String> doneIds,
  ) {
    return WorkoutHeroRailItem(
      id: challengeRailId,
      title: 'Challenges',
      subtitle:
          'Quick sessions open to everyone. Each one adds Flow Score and '
          'keeps your streak going.',
      style: WorkoutHeroRailStyle.wide,
      cards: [
        for (final program in challenges)
          WorkoutHeroCardItem(
            id: program.id,
            target: WorkoutHeroTarget.program,
            title: program.name,
            eyebrow: '${program.averageMinutes} min',
            subtitle: program.days.isEmpty ? null : program.days.first.focus,
            imageUrl: ProgramArtwork.of(program),
            badgeLabel: doneIds.contains(program.id) ? 'Done' : 'Flow Score',
            isDone: doneIds.contains(program.id),
          ),
      ],
    );
  }
}
