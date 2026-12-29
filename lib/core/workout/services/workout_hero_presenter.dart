import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/calisthenics/data/calisthenics_images_data.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_skill.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/workout/models/program_artwork.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/services/workout_extras_data.dart';

class WorkoutHeroPresenter {
  WorkoutHeroPresenter._();

  static const String levelRailId = 'levels';
  static const String goalRailId = 'goals';
  static const String skillRailId = 'skills';
  static const String challengeRailId = 'challenges';
  static const String programRailId = 'programs';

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
    final challengeRail = _challengeRail(
      discipline,
      challenges,
      doneChallengeIds,
    );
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

  static const String wavePlanId = 'wave-plan';
  static const int _waveChoiceIndex = 2;

  static ProgramPromptItem? promptOf(
    List<WorkoutHeroRailItem> rails, {
    WorkoutHeroTarget? waveTarget,
    String? errorMessage,
  }) {
    final rail = rails
        .where((rail) => rail.id != challengeRailId && rail.id != skillRailId)
        .firstOrNull;
    if (rail == null) return null;
    final choices = [
      for (final card in rail.cards)
        if (card.isCurrent) _promptChoiceOf(card),
      for (final card in rail.cards)
        if (!card.isCurrent) _promptChoiceOf(card),
    ];
    return ProgramPromptItem(
      id: rail.id,
      title: switch (rail.id) {
        goalRailId => 'Pick your goal',
        levelRailId => 'Pick your level',
        _ => 'Start your practice',
      },
      choices: waveTarget == null
          ? choices
          : [
              ...choices.take(_waveChoiceIndex),
              _waveChoiceOf(waveTarget),
              ...choices.skip(_waveChoiceIndex),
            ],
      errorMessage: errorMessage,
    );
  }

  static ProgramPromptChoice _waveChoiceOf(WorkoutHeroTarget target) {
    final isBuild = target == WorkoutHeroTarget.waveBuild;
    return ProgramPromptChoice(
      actionLabel: isBuild ? 'Build my plan' : 'Ask WAVE',
      card: WorkoutHeroCardItem(
        id: wavePlanId,
        target: target,
        title: 'Built by WAVE',
        subtitle: isBuild
            ? 'Made from your onboarding answers'
            : 'Tell WAVE what you want to train',
        imageUrl: null,
      ),
    );
  }

  static ProgramPromptChoice _promptChoiceOf(WorkoutHeroCardItem card) {
    final meta = card.metaLabel;
    final isProgram = card.target == WorkoutHeroTarget.program;
    return ProgramPromptChoice(
      actionLabel: isProgram || meta == null ? 'View program' : 'See $meta',
      card: WorkoutHeroCardItem(
        id: card.id,
        target: card.target,
        title: card.title,
        subtitle: isProgram ? meta : card.subtitle,
        imageUrl: card.imageUrl,
        badgeLabel: card.badgeLabel,
        isCurrent: card.isCurrent,
        isLocked: card.isLocked,
      ),
    );
  }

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
              title: CalisthenicsCopy.levelName(level),
              eyebrow: 'Level ${level.order}',
              bolts: _boltsOfCalLevel(level),
              subtitle: CalisthenicsCopy.programName(
                CalisthenicsLibrary.startProgramOf(level),
              ),
              metaLabel: _calMetaOf(CalisthenicsLibrary.startProgramOf(level)),
              metaIcon: AppIcons.calendar,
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
              title: CalisthenicsCopy.programName(program),
              eyebrow: 'Easy',
              bolts: 1,
              subtitle: program.goal,
              metaLabel: _calMetaOf(program),
              metaIcon: AppIcons.calendar,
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
      metaIcon: AppIcons.steps,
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
            metaIcon: AppIcons.program,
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
              metaIcon: AppIcons.program,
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
              metaIcon: AppIcons.calendar,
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
    WorkoutDiscipline discipline,
    List<WorkoutProgramEntity> challenges,
    Set<String> doneIds,
  ) {
    final isCalisthenics = discipline == WorkoutDiscipline.calisthenics;
    return WorkoutHeroRailItem(
      id: challengeRailId,
      title: 'Challenges',
      subtitle: isCalisthenics
          ? 'Quick progressions. Start at the step you can do cleanly, then '
                'move up. Each one adds Flow Score.'
          : 'Quick sessions open to everyone. Each one adds Flow Score and '
                'keeps your streak going.',
      style: WorkoutHeroRailStyle.wide,
      cards: [
        for (final program in challenges)
          if (WorkoutExtrasData.isCalisthenics(program) == isCalisthenics)
            _challengeCardOf(program, doneIds.contains(program.id)),
      ],
    );
  }

  static WorkoutHeroCardItem _challengeCardOf(
    WorkoutProgramEntity program,
    bool isDone,
  ) {
    final steps = program.days.length;
    return WorkoutHeroCardItem(
      id: program.id,
      target: WorkoutHeroTarget.program,
      title: program.name,
      eyebrow: '${program.averageMinutes} min',
      subtitle: steps > 1
          ? program.description
          : program.days.isEmpty
          ? null
          : program.days.first.focus,
      metaLabel: steps > 1 ? '$steps steps' : null,
      metaIcon: AppIcons.steps,
      imageUrl: steps > 1
          ? ProgramArtwork.ofChallenge(program)
          : ProgramArtwork.of(program),
      badgeLabel: isDone ? 'Done' : 'Flow Score',
      isDone: isDone,
    );
  }
}
