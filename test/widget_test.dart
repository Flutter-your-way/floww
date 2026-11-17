import 'package:floww/config/theme/app_mode.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:floww/config/theme/app_theme.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:flutter/material.dart';

import 'support/test_app.dart';

void main() {
  test('all visual modes expose app theme extensions', () {
    for (final mode in AppThemeMode.values) {
      final theme = AppTheme.buildTheme(mode);

      expect(theme.extension<AppColorTokens>(), isNotNull);
      expect(theme.extension<AppGradientTokens>(), isNotNull);
    }
  });

  testWidgets('each visual mode applies its own colour tokens', (tester) async {
    final applied = <AppThemeMode, Color?>{};
    for (final mode in AppThemeMode.values) {
      await tester.pumpWidget(
        TestApp(
          key: ValueKey(mode),
          mode: mode,
          home: Builder(
            builder: (context) {
              applied[mode] = Theme.of(
                context,
              ).extension<AppColorTokens>()?.primary;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(
        applied[mode],
        AppTheme.buildTheme(mode).extension<AppColorTokens>()?.primary,
      );
    }
    expect(applied.values.toSet().length, AppThemeMode.values.length);
  });
}
