import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/theme/app_theme.dart';
import 'package:floww/config/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ForcedThemeMode extends StatelessWidget {
  const ForcedThemeMode({super.key, required this.mode, required this.child});

  final AppThemeMode mode;
  final Widget child;

  static AppThemeMode? forcedOf(BuildContext context) =>
      context.findAncestorWidgetOfExactType<ForcedThemeMode>()?.mode;

  static AppThemeMode of(BuildContext context) =>
      forcedOf(context) ??
      context.select<ThemeModeController, AppThemeMode>(
        (controller) => controller.mode,
      );

  @override
  Widget build(BuildContext context) {
    return Theme(data: AppTheme.buildTheme(mode), child: child);
  }
}
