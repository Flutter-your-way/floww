import 'package:flutter/widgets.dart';

class AppBackgroundAmbient extends InheritedWidget {
  const AppBackgroundAmbient({
    super.key,
    required this.layer,
    required super.child,
  });

  final Widget? layer;

  static Widget? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppBackgroundAmbient>()?.layer;

  @override
  bool updateShouldNotify(AppBackgroundAmbient oldWidget) =>
      oldWidget.layer != layer;
}
