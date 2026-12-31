import 'package:flutter/widgets.dart';

import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_screening.dart';
import 'package:floww/core/calisthenics/services/calisthenics_session_builder.dart';
import 'package:floww/core/calisthenics/data/cal_principles_copy.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';

class CalisthenicsLibraryPresenter {
  CalisthenicsLibraryPresenter._();

  static const int _maxSearchQueries = 3;
  static const int _minSearchQueryLength = 2;
  static const int _namedChecksMax = 2;
  static final RegExp _parenthetical = RegExp(r'\s*\([^)]*\)');
  static final RegExp _nameSeparator = RegExp(r'[/,()&+]');

  static const String newBadge = 'New';

  static List<LibraryGuideItem<CalHubSection>> guidesOf(
    CalLibraryOverview overview, {
    required String principlesTitle,
    required String principlesSummary,
    required bool showPrinciplesBadge,
  }) {
    LibraryGuideItem<CalHubSection>? fromTile(
      CalHubSection section,
      String title,
      IconData icon,
    ) {
      for (final tile in overview.tiles) {
        if (tile.section != section) continue;
        return LibraryGuideItem(
          value: section,
          icon: icon,
          title: title,
          subtitle: tile.subtitle,
          isAlert: tile.isAlert,
        );
      }
      return null;
    }

    final tiles = [
      fromTile(CalHubSection.skills, 'Skills', AppIcons.calisthenics),
      fromTile(
        CalHubSection.retest,
        CalisthenicsCopy.levelUpTest,
        AppIcons.program,
      ),
      fromTile(
        CalHubSection.screening,
        CalisthenicsCopy.bodyCheck,
        AppIcons.shield,
      ),
      fromTile(CalHubSection.levels, 'Levels', AppIcons.skillLevel),
      fromTile(CalHubSection.ladders, 'Easier & harder', AppIcons.trendUp),
    ];
    final alerts = [
      for (final tile in tiles)
        if (tile != null && tile.isAlert) tile,
    ];
    return [
      ...alerts,
      for (final tile in tiles)
        if (tile != null && !tile.isAlert) tile,
      LibraryGuideItem(
        value: CalHubSection.routine,
        icon: AppIcons.streak,
        title: 'Warm-up & cooldown',
        subtitle: '${overview.dayName} routine, move by move.',
      ),
      LibraryGuideItem(
        value: CalHubSection.principles,
        icon: AppIcons.read,
        title: principlesTitle,
        subtitle: principlesSummary,
        badge: showPrinciplesBadge ? newBadge : null,
      ),
      const LibraryGuideItem(
        value: CalHubSection.conditioning,
        icon: AppIcons.walk,
        title: 'Conditioning',
        subtitle: 'Zone-2 base and mobility targets for skills.',
      ),
      const LibraryGuideItem(
        value: CalHubSection.adaptations,
        icon: AppIcons.filter,
        title: 'Adaptations',
        subtitle: 'Body size, age, pregnancy, injury, no equipment.',
      ),
      const LibraryGuideItem(
        value: CalHubSection.program,
        icon: AppIcons.calendar,
        title: 'Your pathway',
        subtitle: 'How WAVE moves you between programs and levels.',
      ),
    ];
  }

  static List<String> searchQueriesOf(String moveId, {String? name}) {
    final exercise = CalisthenicsLibrary.exercise(moveId);
    final base = name ?? nameOf(moveId);
    final short = base.replaceAll(_parenthetical, '').trim();
    final skill = CalisthenicsLibrary.skill(exercise?.skillId)?.name;
    return {base, short, ?skill}.take(_maxSearchQueries).toList();
  }

  static List<String> workoutSearchQueriesOf(String moveId, String name) {
    final base = name.trim();
    final parts = base
        .split(_nameSeparator)
        .map((part) => part.trim())
        .where((part) => part.length >= _minSearchQueryLength);
    return {
      ...searchQueriesOf(moveId, name: base),
      ...parts,
    }.take(_maxSearchQueries).toList();
  }

  static String nameOf(String moveId) =>
      CalisthenicsLibrary.exercise(moveId)?.name ??
      CalisthenicsLibrary.drill(moveId)?.name ??
      moveId;

  static List<CalRoutineItem> routineOf(List<CalPlannedItem> items) => [
    for (final item in items)
      CalRoutineItem(
        moveId: item.exerciseId,
        name: item.name,
        detail: CalisthenicsCopy.readable(
          [
            item.dose,
            item.purpose,
          ].where((text) => text.isNotEmpty).join(' · '),
        ),
      ),
  ];

  static CalLibraryOverview overviewOf(
    CalProgram program,
    CalisthenicsProfile profile, {
    required DateTime date,
    String? dayName,
  }) {
    final day = CalisthenicsSessionBuilder.dayFor(
      program,
      name: dayName,
      index: 0,
    )!;
    final week = profile.state.programId == program.id
        ? profile.state.weekAt(date, program.weeks) ?? 1
        : 1;
    final session = CalisthenicsSessionBuilder.build(
      program: program,
      day: day,
      week: week,
      profile: profile,
      addOn: CalisthenicsLibrary.program(
        CalisthenicsPathways.addOnFor(program.id),
      ),
    );
    final pending = CalisthenicsScreening.dueOf(profile, date);
    final primary = CalisthenicsLibrary.skill(profile.activePrimary)?.name;
    final secondary = CalisthenicsLibrary.skill(profile.activeSecondary)?.name;
    final period = CalisthenicsLibrary.periodWeekOf(program.id, week);
    return CalLibraryOverview(
      programTitle: CalisthenicsCopy.programName(program),
      programSubtitle:
          '${CalisthenicsCopy.levelName(program.level)} · ${program.weeks} weeks · '
          '${program.sessionsPerWeek} days/wk · ${program.sessionLength}',
      dayName: day.name,
      warmUp: routineOf([
        for (final item in session.items)
          if (item.kind == CalItemKind.warmUp) item,
      ]),
      coolDown: routineOf([
        for (final item in session.items)
          if (item.kind == CalItemKind.coolDown) item,
      ]),
      tiles: [
        CalHubTileItem(
          section: CalHubSection.screening,
          title: CalisthenicsCopy.bodyCheck,
          subtitle: pending.isEmpty
              ? 'All checks are up to date.'
              : pending.length > _namedChecksMax
              ? '${pending.length} checks to do. About 10 minutes.'
              : '${pending.length == 1 ? 'One check' : 'Two checks'} to do: '
                    '${pending.map((s) => s.name.toLowerCase()).join(', ')}',
          what:
              'A few simple moves for your wrists, shoulders and hips, so '
              'WAVE knows which exercises and skills are safe for you.',
          when:
              'Once before you start, then every 8 weeks or after any '
              'injury.',
          actionLabel: pending.isEmpty ? 'Review body check' : 'Do body check',
          isAlert: pending.isNotEmpty,
        ),
        CalHubTileItem(
          section: CalHubSection.skills,
          title: 'Skills',
          subtitle: primary == null
              ? 'No skill picked yet.'
              : 'Main: $primary${secondary == null ? '' : ' · Extra: $secondary'}',
          what:
              'Pick one main skill and one extra, like the handstand or front '
              'lever. WAVE adds the next step of each to your sessions.',
          when:
              'Any time. A locked skill tells you exactly what to build '
              'first.',
          actionLabel: primary == null ? 'Choose a skill' : 'Change skills',
        ),
        CalHubTileItem(
          section: CalHubSection.retest,
          title: CalisthenicsCopy.levelUpTest,
          subtitle: period.isTest
              ? 'This is your test week.'
              : 'Not due yet. You can take it early.',
          what:
              'Hit the numbers for the next level, like push-ups, pull-ups '
              'and holds. Pass 80% of them and WAVE moves you up.',
          when: period.isTest
              ? 'Now. Log your results this week.'
              : 'In your test week, or when WAVE says you are ready.',
          actionLabel: 'Take the level-up test',
          isAlert: period.isTest,
        ),
        const CalHubTileItem(
          section: CalHubSection.levels,
          title: 'Levels and level tests',
          subtitle: 'Ultra Beginner to Advanced.',
          what:
              'The five levels, the programs in each and the test to enter '
              'each one.',
          when: 'Read it once so you know where you are heading.',
          actionLabel: 'See all levels',
        ),
        CalHubTileItem(
          section: CalHubSection.ladders,
          title: 'Easier and harder versions',
          subtitle: '${laddersOf(program.level).length} move ladders.',
          what:
              'Every move from easiest to hardest, so you can swap when a '
              'move is too hard or too easy today.',
          when: 'Whenever a move does not feel right.',
          actionLabel: 'See versions',
        ),
      ],
    );
  }

  static List<CalLadderItem> laddersOf(CalLevel level) {
    final byId = <String, List<CalLadderStepItem>>{};
    final names = <String, String>{};
    for (final step in CalisthenicsLibrary.ladderSteps) {
      names[step.ladderId] = CalisthenicsCopy.readable(step.track);
      byId
          .putIfAbsent(step.ladderId, () => [])
          .add(
            CalLadderStepItem(
              step: step.step,
              name: CalisthenicsCopy.readable(step.exercise),
              levelLabel: CalisthenicsCopy.readable(step.levels),
              target: CalisthenicsCopy.readable(step.target),
              advanceWhen: CalisthenicsCopy.readable(step.advanceWhen),
              regressIf: CalisthenicsCopy.readable(step.regressIf),
              cues: CalisthenicsCopy.readable(step.cues),
              isYourLevel: step.levels.contains(level.code),
            ),
          );
    }
    return [
      for (final entry in byId.entries)
        CalLadderItem(name: names[entry.key] ?? entry.key, steps: entry.value),
    ];
  }

  static int get principleCount => CalPrinciplesCopy.principles.length;

  static int get stopRuleCount => CalPrinciplesCopy.stopRules.length;
}
