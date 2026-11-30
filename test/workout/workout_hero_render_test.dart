import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/services/calisthenics_catalog.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';
import 'package:floww/core/workout/services/workout_extras_data.dart';
import 'package:floww/core/workout/services/workout_hero_presenter.dart';
import 'package:floww/core/workout/widgets/active_program_card.dart';
import 'package:floww/core/workout/widgets/discipline_today_panel.dart';
import 'package:floww/core/workout/widgets/program_discipline_switcher.dart';
import 'package:floww/core/workout/widgets/program_explore_section.dart';

import '../support/test_app.dart';

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(
      File(path).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  await loader.load();
}

WorkoutHeroCardItem _withoutImage(WorkoutHeroCardItem card) =>
    WorkoutHeroCardItem(
      id: card.id,
      target: card.target,
      title: card.title,
      imageUrl: null,
      eyebrow: card.eyebrow,
      bolts: card.bolts,
      subtitle: card.subtitle,
      metaLabel: card.metaLabel,
      badgeLabel: card.badgeLabel,
      isCurrent: card.isCurrent,
      isLocked: card.isLocked,
      isDone: card.isDone,
    );

List<WorkoutHeroRailItem> _railsOf(WorkoutDiscipline discipline) {
  final all = <WorkoutProgramEntity>[
    ...WorkoutCatalogData.programs,
    ...CalisthenicsCatalog.programs,
  ];
  return [
    for (final rail in WorkoutHeroPresenter.railsOf(
      discipline: discipline,
      programs: [
        for (final program in all)
          if (discipline.matches(program)) program,
      ],
      challenges: WorkoutExtrasData.challenges,
      doneChallengeIds: {WorkoutExtrasData.challenges.first.id},
      activeProgramId: null,
      calLevel: CalLevel.ub,
      gymLevel: null,
      isUnlocked: false,
    ))
      WorkoutHeroRailItem(
        id: rail.id,
        title: rail.title,
        subtitle: rail.subtitle,
        style: rail.style,
        cards: [for (final card in rail.cards) _withoutImage(card)],
      ),
  ];
}

Future<void> _pump(WidgetTester tester, double width, Widget child) async {
  tester.view.physicalSize = Size(width * 3, 2400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    TestApp(
      mode: AppThemeMode.flow,
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [child],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(() async {
    await _loadFont(
      'HankenGrotesk',
      'assets/fonts/HankenGrotesk-VariableFont_wght.ttf',
    );
    await _loadFont('Syne', 'assets/fonts/Syne-VariableFont_wght.ttf');
  });

  for (final width in [360.0, 390.0, 430.0]) {
    for (final discipline in WorkoutDiscipline.values) {
      testWidgets('${discipline.label} programs render at $width', (
        tester,
      ) async {
        final rails = _railsOf(discipline);
        await _pump(
          tester,
          width,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProgramDisciplineSwitcher(
                disciplines: [
                  for (final item in WorkoutDiscipline.values)
                    ProgramFilterItem(
                      value: item,
                      label: item.label,
                      isSelected: item == discipline,
                    ),
                ],
                onSelect: (_) {},
              ),
              const SizedBox(height: 16),
              const ActiveProgramCard(
                program: ActiveProgramItem(
                  name: 'Strength Foundation (Upper / Lower)',
                  scheduleLabel: 'Week 3 of 12 · 4 days/week',
                  statusLabel: 'ACTIVE',
                  levelLabel: 'Beginner to Intermediate · 10 weeks remaining',
                  progressLabel: '25% complete',
                  progress: 0.25,
                  isWave: true,
                ),
              ),
              const SizedBox(height: 16),
              ProgramExploreSection(rails: rails, onOpenCard: (_) {}),
            ],
          ),
        );
        expect(tester.takeException(), isNull);
        for (final rail in rails) {
          expect(find.text(rail.title), findsOneWidget);
        }
      });
    }

    testWidgets('other-discipline Today panel renders at $width', (
      tester,
    ) async {
      await _pump(
        tester,
        width,
        DisciplineTodayPanel(
          today: DisciplineTodayItem(
            title: 'Yoga today',
            message:
                'Your plan today is Gym. Anything you add from Yoga sits on '
                'top of it, and WAVE counts it toward your Flow Score.',
            planActionLabel: 'Go to Gym',
            sessions: const [
              DisciplineSessionItem(
                id: 'a',
                title: 'Morning Hatha Flow',
                metaLabel: '8 poses · 25 min',
              ),
              DisciplineSessionItem(
                id: 'b',
                title: 'Hip Opener',
                metaLabel: 'In progress',
                isActive: true,
              ),
            ],
            rails: _railsOf(WorkoutDiscipline.yoga),
          ),
          onGoToPlan: () {},
          onOpenSession: (_) {},
          onOpenCard: (_) {},
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Go to Gym'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
    });
  }
}
