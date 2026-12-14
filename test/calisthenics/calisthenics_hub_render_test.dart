import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/view_models/calisthenics_moves_view_model.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/view_models/calisthenics_hub_view_model.dart';
import 'package:floww/core/calisthenics/views/cal_skill_detail_view.dart';
import 'package:floww/core/calisthenics/views/calisthenics_hub_view.dart';

import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library_presenter.dart';
import 'package:floww/core/calisthenics/widgets/cal_set_rating_card.dart';
import 'package:floww/core/calisthenics/widgets/calisthenics_library_section.dart';
import 'package:floww/core/workout/models/set_type.dart';

import '../support/test_app.dart';

Future<void> _loadFont(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(
      File(path).readAsBytes().then((bytes) => ByteData.view(bytes.buffer)),
    );
  await loader.load();
}

Future<void> _pump(WidgetTester tester, Widget child, CalHubArgs args) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    TestApp(
      mode: AppThemeMode.flow,
      home: ChangeNotifierProvider(
        create: (_) => CalisthenicsHubViewModel(args),
        child: child,
      ),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() async {
    await _loadFont(
      'HankenGrotesk',
      'assets/fonts/HankenGrotesk-VariableFont_wght.ttf',
    );
  });

  testWidgets('hub overview renders', (tester) async {
    await _pump(tester, const CalisthenicsHubView(), const CalHubArgs());
    expect(tester.takeException(), isNull);
    expect(find.text('Calisthenics'), findsWidgets);
    expect(find.text('Body check'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'\b(UB|BG|BI|IA|AD)-0\d')),
      findsNothing,
    );
  });

  for (final section in CalHubSection.values) {
    testWidgets('hub section ${section.name} renders', (tester) async {
      await _pump(
        tester,
        const CalisthenicsHubView(),
        CalHubArgs(section: section),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final skill in ['SK-FL', 'SK-BL', 'SK-HS1', 'SK-MU']) {
    testWidgets('skill detail $skill renders', (tester) async {
      await _pump(
        tester,
        CalSkillDetailView(skillId: skill),
        const CalHubArgs(),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Stage'), findsWidgets);
    });
  }

  Future<CalisthenicsMovesViewModel> pumpLibrary(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 2400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final overview = CalisthenicsLibraryPresenter.overviewOf(
      CalisthenicsLibrary.program('UB-02')!,
      CalisthenicsProfile.standard,
      date: DateTime(2026, 11, 16),
    );
    final viewModel = CalisthenicsMovesViewModel(() => CalLevel.bg);
    await tester.pumpWidget(
      TestApp(
        mode: AppThemeMode.flow,
        home: ChangeNotifierProvider.value(
          value: viewModel,
          child: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                CalisthenicsLibrarySection(
                  guides: CalisthenicsLibraryPresenter.guidesOf(
                    overview,
                    principlesTitle: 'Principles & safety',
                    principlesSummary: '8 principles · 4 stop rules',
                    showPrinciplesBadge: true,
                  ),
                  onOpenGuide: (_) {},
                  onOpenMove: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return viewModel;
  }

  testWidgets('exercises library renders guides, rail and moves', (
    tester,
  ) async {
    await pumpLibrary(tester);
    expect(tester.takeException(), isNull);
    for (final title in ['GUIDES', 'Skills', 'Body check', 'Levels']) {
      expect(find.text(title), findsWidgets);
    }
    for (final label in ['Your level', 'All', 'Push', 'Pull', 'Legs']) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.text('New'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'\b(UB|BG|BI|IA|AD)-0\d')),
      findsNothing,
    );
    expect(find.textContaining(RegExp(r'\bSK-[A-Z0-9]+')), findsNothing);
    expect(find.textContaining(RegExp(r'\bEX-\d+')), findsNothing);
  });

  testWidgets('exercises library drills into a category and searches', (
    tester,
  ) async {
    final viewModel = await pumpLibrary(tester);
    viewModel.selectFocus(
      viewModel.focusItems.firstWhere((item) => item.label == 'Skills'),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('Handstand'), findsWidgets);
    expect(find.text('Front lever'), findsWidgets);
    viewModel.search('zzzz');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(viewModel.emptyMessage), findsOneWidget);
  });

  testWidgets('set rating card renders', (tester) async {
    await tester.pumpWidget(
      TestApp(
        mode: AppThemeMode.flow,
        home: Scaffold(
          body: CalSetRatingCard(
            form: SetForm.clean,
            pain: 4,
            maxPain: 10,
            onForm: (_) {},
            onPain: (_) {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });
}
