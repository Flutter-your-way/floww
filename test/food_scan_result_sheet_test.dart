import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/core/nutrition/models/food_review_kind.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/providers/food_photo_provider.dart';
import 'package:floww/core/nutrition/services/food_image_service.dart';
import 'package:floww/core/nutrition/view_models/food_scan_result_view_model.dart';
import 'package:floww/core/nutrition/views/food_scan_result_sheet.dart';
import 'package:floww/core/nutrition/widgets/food_photo.dart';
import 'package:floww/navigation/services/navigation_service.dart';

import 'fakes/fake_custom_food_service.dart';
import 'fakes/fake_nutrition_log_service.dart';

import 'support/settle.dart';
import 'support/shot_fonts.dart';
import 'support/test_app.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'support/find_glyph.dart';

const _shotKey = ValueKey('shot');
const _photoPath = 'assets/images/workout_types/yoga.jpg';
const _shotDir = String.fromEnvironment('SHOT_DIR');

Future<void> _shoot(WidgetTester tester, String name) async {
  if (_shotDir.isEmpty) return;
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await settle(tester);
  final boundary =
      tester.renderObject(find.byKey(_shotKey)) as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_shotDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

class _FakePhotos implements FoodImageService {
  final List<String> lookups = [];
  String? found;

  @override
  Future<String?> lookup(String name) async {
    lookups.add(name);
    return found;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<String?>.value();
}

void main() {
  late _FakePhotos photos;
  late FoodModel food;

  setUp(() => photos = _FakePhotos());

  setUpAll(() async {
    await loadShotFonts();
    food = FoodModel.fromJson(
      jsonDecode(File('test/fixtures/food_model.json').readAsStringSync())
          as Map<String, dynamic>,
    );
  });

  Future<FakeNutritionLogService> openSheet(
    WidgetTester tester, {
    FoodModel? reviewed,
    Uint8List? photo,
    FoodReviewKind kind = FoodReviewKind.scan,
  }) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = FakeNutritionLogService();
    await tester.pumpWidget(
      RepaintBoundary(
        key: _shotKey,
        child: ChangeNotifierProvider(
          create: (_) => FoodPhotoProvider(photos),
          child: TestApp(
            mode: AppThemeMode.flow,
            navigatorKey: NavigationService.navigatorKey,
            home: const Scaffold(),
          ),
        ),
      ),
    );
    showAppFloatingSheet<void>(
      context: tester.element(find.byType(Scaffold)),
      builder: (_) => ChangeNotifierProvider(
        create: (_) => FoodScanResultViewModel(
          reviewed ?? food,
          NutritionGoal.defaults,
          service,
          DateTime.now(),
          customFoodService: FakeCustomFoodService(),
          photo: photo,
          kind: kind,
        ),
        child: const FoodScanResultSheet(),
      ),
    );
    await settle(tester);
    return service;
  }

  testWidgets('edits flow back into the review and get saved', (tester) async {
    final service = await openSheet(tester);

    expect(find.text('AI Food Scan'), findsOneWidget);
    expect(find.text('Grilled chicken rice bowl (estimated)'), findsOneWidget);

    await tester.tap(find.text('Edit Meal'));
    await settle(tester);
    expect(find.text('Edit Nutrients'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Grilled chicken rice bowl'),
      'Chicken bowl',
    );
    await tester.enterText(find.widgetWithText(TextFormField, '567'), '480');
    await tester.tap(find.text('Back'));
    await settle(tester);

    expect(find.text('Chicken bowl'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is RollingText && w.text == '480'),
      findsOneWidget,
    );

    await tester.tap(find.text('Add to Log'));
    await settle(tester);

    final saved = service.foodLogs.single;
    expect(saved.food.name, 'Chicken bowl');
    expect(saved.macros.calories, 480);
    expect(find.byType(FoodScanResultSheet), findsNothing);
  });

  testWidgets('system back while editing returns to the review', (
    tester,
  ) async {
    final service = await openSheet(tester);

    await tester.tap(find.text('Edit Meal'));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(find.text('AI Food Scan'), findsOneWidget);
    expect(find.text('Edit Nutrients'), findsNothing);
    expect(service.foodLogs, isEmpty);
  });

  testWidgets('closing the sheet discards without saving', (tester) async {
    final service = await openSheet(tester);

    await tester.tap(findGlyph(AppIcons.close));
    await settle(tester);

    expect(service.foodLogs, isEmpty);
    expect(find.byType(FoodScanResultSheet), findsNothing);
  });

  testWidgets('typed food shows the photo found for its name', (tester) async {
    photos.found = _photoPath;
    await openSheet(
      tester,
      reviewed: food.copyWith(name: 'Mango'),
      kind: FoodReviewKind.typed,
    );

    final image = tester.widget<Image>(
      find.descendant(of: find.byType(FoodPhoto), matching: find.byType(Image)),
    );
    final source = (image.image as ResizeImage).imageProvider;
    expect((source as AssetImage).assetName, _photoPath);
    expect(photos.lookups, ['Mango']);
    await _shoot(tester, 'typed');
  });

  testWidgets('typed food without a photo is looked up by its plain name', (
    tester,
  ) async {
    await openSheet(tester, kind: FoodReviewKind.typed);

    expect(photos.lookups, ['Grilled chicken rice bowl']);
    expect(
      find.descendant(
        of: find.byType(FoodPhoto),
        matching: findGlyph(AppIcons.meal),
      ),
      findsOneWidget,
    );
    await _shoot(tester, 'fallback');
  });

  testWidgets('a scan shows the photo that was taken', (tester) async {
    final photo = File(_photoPath).readAsBytesSync();
    await openSheet(tester, photo: photo);

    final image = tester.widget<Image>(
      find.descendant(of: find.byType(FoodPhoto), matching: find.byType(Image)),
    );
    final source = (image.image as ResizeImage).imageProvider;
    expect((source as MemoryImage).bytes, photo);
    expect(photos.lookups, isEmpty);
    await tester.ensureVisible(find.byType(FoodPhoto));
    await settle(tester);
    await _shoot(tester, 'scan');
  });
}
