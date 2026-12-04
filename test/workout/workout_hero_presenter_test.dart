import 'package:flutter_test/flutter_test.dart';

import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/services/calisthenics_catalog.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';
import 'package:floww/core/workout/services/workout_extras_data.dart';
import 'package:floww/core/workout/services/workout_hero_presenter.dart';

final RegExp _code = RegExp(
  r'\b(?:UB|BG|BI|IA|AD)(?:-0\d)?\b|\bSK-[A-Z0-9]+|\bEX-\d{4}\b|\bS\d{1,2}\b',
);

List<WorkoutHeroRailItem> _railsOf(
  WorkoutDiscipline discipline, {
  CalLevel? calLevel,
}) {
  final all = <WorkoutProgramEntity>[
    ...WorkoutCatalogData.programs,
    ...CalisthenicsCatalog.programs,
  ];
  return WorkoutHeroPresenter.railsOf(
    discipline: discipline,
    programs: [
      for (final program in all)
        if (discipline.matches(program)) program,
    ],
    challenges: [
      ...WorkoutExtrasData.challenges,
      ...WorkoutExtrasData.calisthenicsChallenges,
    ],
    doneChallengeIds: const {},
    activeProgramId: null,
    calLevel: calLevel,
    gymLevel: null,
    isUnlocked: true,
  );
}

WorkoutHeroRailItem _rail(List<WorkoutHeroRailItem> rails, String id) =>
    rails.firstWhere((rail) => rail.id == id);

void main() {
  group('calisthenics rails', () {
    final rails = _railsOf(
      WorkoutDiscipline.calisthenics,
      calLevel: CalLevel.bg,
    );

    test('order is level, skill, challenges', () {
      expect(
        [for (final rail in rails) rail.id],
        [
          WorkoutHeroPresenter.levelRailId,
          WorkoutHeroPresenter.skillRailId,
          WorkoutHeroPresenter.challengeRailId,
        ],
      );
    });

    test('five level cards with full names and the user level marked', () {
      final levels = _rail(rails, WorkoutHeroPresenter.levelRailId).cards;
      expect(
        [for (final card in levels) card.title],
        [
          'Ultra Beginner',
          'Beginner',
          'Beginner to Intermediate',
          'Intermediate to Advanced',
          'Advanced',
        ],
      );
      expect(
        [for (final card in levels) card.isCurrent],
        [false, true, false, false, false],
      );
    });

    test('skills start with the unlock programs, then every skill track', () {
      final skills = _rail(rails, WorkoutHeroPresenter.skillRailId).cards;
      expect(skills.first.title, 'Unlock Your First Push-up');
      expect(skills[1].title, 'Unlock Your First Pull-up');
      expect(skills.first.target, WorkoutHeroTarget.program);
      expect(
        skills.where((card) => card.target == WorkoutHeroTarget.skill).length,
        21,
      );
    });

    test('challenges earn Flow Score', () {
      final challenges = _rail(
        rails,
        WorkoutHeroPresenter.challengeRailId,
      ).cards;
      expect(challenges, isNotEmpty);
      expect(
        challenges.every((card) => card.badgeLabel == 'Flow Score'),
        isTrue,
      );
    });

    test('challenges are calisthenics progressions with steps', () {
      final challenges = _rail(
        rails,
        WorkoutHeroPresenter.challengeRailId,
      ).cards;
      expect(
        [for (final card in challenges) card.id],
        [
          for (final program in WorkoutExtrasData.calisthenicsChallenges)
            program.id,
        ],
      );
      for (final card in challenges) {
        expect(card.metaLabel, '3 steps', reason: card.title);
        expect(card.subtitle, isNotNull, reason: card.title);
      }
    });

    test('no card shows an internal code', () {
      for (final rail in rails) {
        for (final card in rail.cards) {
          for (final text in [
            card.title,
            card.subtitle,
            card.eyebrow,
            card.metaLabel,
          ]) {
            if (text == null) continue;
            expect(text, isNot(matches(_code)), reason: text);
          }
        }
      }
    });

    test('no level is marked without a calisthenics placement', () {
      final levels = _rail(
        _railsOf(WorkoutDiscipline.calisthenics),
        WorkoutHeroPresenter.levelRailId,
      ).cards;
      expect(levels.any((card) => card.isCurrent), isFalse);
    });
  });

  test('gym keeps goal cards such as Raw strength and Muscle & size', () {
    final rails = _railsOf(WorkoutDiscipline.gym);
    final goals = _rail(rails, WorkoutHeroPresenter.goalRailId).cards;
    expect([
      for (final card in goals) card.title,
    ], containsAll(['Raw strength', 'Muscle & size']));
    final challenges = _rail(rails, WorkoutHeroPresenter.challengeRailId).cards;
    expect(
      challenges.any(
        (card) => card.id.startsWith(WorkoutExtrasData.calisthenicsPrefix),
      ),
      isFalse,
    );
    expect(
      rails.any((rail) => rail.id == WorkoutHeroPresenter.skillRailId),
      isFalse,
    );
  });

  group('readable copy', () {
    test('replaces codes and jargon with names', () {
      final text = CalisthenicsCopy.readable(
        'Work your current SK-HS1 stage. Needs Screening S1. Pass the '
        'entry gate, then retest. Covered by UB-01 (UB–BG).',
      );
      expect(text, isNot(matches(_code)));
      expect(text, contains('Handstand 1'));
      expect(text, contains('Body check wrist extension'));
      expect(text, contains('level test'));
      expect(text, contains('level-up test'));
      expect(text, contains('Ultra Beginner Full-Body Foundation'));
      expect(text, contains('Ultra Beginner–Beginner'));
    });

    test('names the unlock programs the same way everywhere', () {
      expect(
        CalisthenicsCopy.programNameOf(CalisthenicsPathways.push),
        'Unlock Your First Push-up',
      );
      expect(
        CalisthenicsCopy.programNameOf(CalisthenicsPathways.pull),
        'Unlock Your First Pull-up',
      );
      final stored = CalisthenicsCopy.readable(
        'UB-02 From Plank to 10 Push-ups + UB-04. Move up to BG-01 · '
        'Beginner Strength Builder',
      );
      expect(stored, isNot(matches(_code)));
      expect(
        stored,
        'Unlock Your First Push-up + Lower Body, Hinge & Core Add-on. Move up '
        'to Beginner Strength Builder',
      );
    });

    test('pathway titles carry no codes', () {
      const passed = {
        CalisthenicsPlacement.pushUps: 100.0,
        CalisthenicsPlacement.pullUps: 100.0,
        CalisthenicsPlacement.squats: 100.0,
        CalisthenicsPlacement.plank: 600.0,
      };
      for (final results in <Map<String, double>>[
        {},
        {...passed, CalisthenicsPlacement.pullUps: 0},
        {...passed, CalisthenicsPlacement.pushUps: 0},
        passed,
      ]) {
        for (final id in [
          CalisthenicsPathways.foundation,
          CalisthenicsPathways.push,
          CalisthenicsPathways.pull,
          'BG-01',
          'BI-01',
          'AD-01',
        ]) {
          for (final queued in [null, CalisthenicsPathways.pull]) {
            final title = CalisthenicsPathways.afterRetest(
              id,
              results,
              queuedProgramId: queued,
            ).title;
            expect(title, isNot(matches(_code)), reason: title);
          }
        }
      }
    });

    test('is stable when applied twice', () {
      const raw = 'Retest the S3 gate after SK-BL stage 2.';
      final once = CalisthenicsCopy.readable(raw);
      expect(CalisthenicsCopy.readable(once), once);
    });
  });
}
