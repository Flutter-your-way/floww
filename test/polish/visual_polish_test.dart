import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/config/widgets/progress/app_progress_ring.dart';
import 'package:floww/core/calisthenics/data/cal_principles_copy.dart';
import 'package:floww/core/calisthenics/widgets/cal_principles_body.dart';
import 'package:floww/core/progress/models/progress_view_data.dart';
import 'package:floww/core/progress/widgets/progress_bar_chart.dart';
import 'package:floww/navigation/widgets/lazy_tab_stack.dart';

import '../support/test_app.dart';

Widget _host(Widget child) => TestApp(
  mode: AppThemeMode.restore,
  home: Scaffold(
    body: Center(child: SizedBox(width: 300, child: child)),
  ),
);

double _fillHeight(WidgetTester tester) {
  final boxes = tester.widgetList<SizedBox>(
    find.descendant(
      of: find.byType(ProgressBarChart),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox &&
            widget.height != null &&
            widget.child is Stack,
      ),
    ),
  );
  return boxes.first.height!;
}

void main() {
  testWidgets('progress bar paints the gradient it is given', (tester) async {
    late LinearGradient protein;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) {
            protein = context.gradients.proteinFill;
            return AppProgressBar(progress: 0.5, gradient: protein);
          },
        ),
      ),
    );

    final painted = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((box) => box.decoration)
        .whereType<ShapeDecoration>()
        .map((decoration) => decoration.gradient)
        .whereType<LinearGradient>();
    expect(painted.any((gradient) => gradient == protein), isTrue);
  });

  testWidgets('macro fills differ from the restore mode fill', (tester) async {
    await tester.pumpWidget(_host(const SizedBox()));
    final context = tester.element(find.byType(SizedBox).last);
    final gradients = context.gradients;
    expect(gradients.proteinFill, isNot(gradients.progressFill));
    expect(gradients.carbsFill, isNot(gradients.fatsFill));
  });

  testWidgets('progress bars rise from zero', (tester) async {
    const bars = [
      ProgressBarPoint(label: 'Mon', fraction: 0.8, badgeLabel: '80'),
      ProgressBarPoint(label: 'Tue', fraction: 0.4, badgeLabel: '40'),
    ];
    await tester.pumpWidget(
      _host(const ProgressBarChart(bars: bars, trackHeight: 100)),
    );

    expect(_fillHeight(tester), 0);
    await tester.pump(AppMotion.chartRise);
    expect(_fillHeight(tester), closeTo(80, 0.01));
  });

  testWidgets('switching tabs does not replay the ring', (tester) async {
    Widget tabs(int index) => _host(
      LazyTabStack(
        index: index,
        children: const [
          AppProgressRing(progress: 0.6, child: SizedBox()),
          SizedBox(),
        ],
      ),
    );
    double painted() =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(AppProgressRing),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as AppProgressRingPainter)
            .progress;

    await tester.pumpWidget(tabs(0));
    await tester.pump(AppMotion.medium);
    expect(painted(), closeTo(0.6, 0.001));

    await tester.pumpWidget(tabs(1));
    await tester.pumpAndSettle();
    await tester.pumpWidget(tabs(0));
    await tester.pump();
    expect(painted(), closeTo(0.6, 0.001));
  });

  testWidgets('principles body shows the curated copy', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 2400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      TestApp(
        mode: AppThemeMode.flow,
        home: const Scaffold(
          body: SingleChildScrollView(child: CalPrinciplesBody()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(CalPrinciplesCopy.principles, hasLength(8));
    expect(CalPrinciplesCopy.stopRules, hasLength(4));
    for (final item in CalPrinciplesCopy.principles) {
      expect(find.text(item.title), findsOneWidget);
    }
    expect(find.text(CalPrinciplesCopy.stopRulesHeading), findsOneWidget);
    expect(find.text(CalPrinciplesCopy.disclaimer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
