import 'package:floww/core/calisthenics/data/generated/cal_ladders_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_reference_data.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_screening.dart';
import 'package:floww/core/calisthenics/services/calisthenics_session_builder.dart';

class CalisthenicsLibraryPresenter {
  CalisthenicsLibraryPresenter._();

  static const int _maxSearchQueries = 3;
  static final RegExp _parenthetical = RegExp(r'\s*\([^)]*\)');

  static List<String> searchQueriesOf(String moveId, {String? name}) {
    final exercise = CalisthenicsLibrary.exercise(moveId);
    final base = name ?? nameOf(moveId);
    final short = base.replaceAll(_parenthetical, '').trim();
    final skill = CalisthenicsLibrary.skill(exercise?.skillId)?.name;
    return {base, short, ?skill}.take(_maxSearchQueries).toList();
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
        detail: [
          item.dose,
          item.purpose,
        ].where((text) => text.isNotEmpty).join(' · '),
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
      programTitle: '${program.id} · ${program.name}',
      programSubtitle:
          '${program.level.title} · ${program.weeks} weeks · '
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
          section: CalHubSection.retest,
          title: period.isTest ? 'Test week: retest your gates' : 'Gate retest',
          subtitle: period.isTest
              ? 'Log your results and WAVE follows the pathway.'
              : 'Ready to move up? Log your gate results and WAVE routes '
                    'your next program.',
          isAlert: period.isTest,
        ),
        CalHubTileItem(
          section: CalHubSection.screening,
          title: 'Screening',
          subtitle: pending.isEmpty
              ? 'All safety screens current.'
              : '${pending.length} screen${pending.length == 1 ? '' : 's'} '
                    'to complete: ${pending.map((s) => s.id).join(', ')}',
          isAlert: pending.isNotEmpty,
        ),
        CalHubTileItem(
          section: CalHubSection.skills,
          title: 'Skills',
          subtitle: primary == null
              ? 'Pick a primary skill from 21 tracks.'
              : 'Primary: $primary${secondary == null ? '' : ' · Secondary: $secondary'}',
        ),
        const CalHubTileItem(
          section: CalHubSection.levels,
          title: 'Levels & programs',
          subtitle: 'Ultra Beginner → Advanced: 8 programs and their gates.',
        ),
        CalHubTileItem(
          section: CalHubSection.ladders,
          title: 'Progressions',
          subtitle: '${laddersOf(program.level).length} swap ladders.',
        ),
      ],
    );
  }

  static List<CalLadderItem> laddersOf(CalLevel level) {
    final byId = <String, List<CalLadderStepItem>>{};
    final names = <String, String>{};
    for (final step in CalLaddersData.steps) {
      names[step.ladderId] = step.track;
      byId
          .putIfAbsent(step.ladderId, () => [])
          .add(
            CalLadderStepItem(
              step: step.step,
              name: step.exercise,
              levelLabel: step.levels,
              target: step.target,
              advanceWhen: step.advanceWhen,
              regressIf: step.regressIf,
              cues: step.cues,
              isYourLevel: step.levels.contains(level.code),
            ),
          );
    }
    return [
      for (final entry in byId.entries)
        CalLadderItem(name: names[entry.key] ?? entry.key, steps: entry.value),
    ];
  }

  static List<String> get principles => [
    for (final item in CalReferenceData.principles)
      '${item.principle}: ${item.application}',
  ];

  static List<String> get safety => CalReferenceData.safety;
}
