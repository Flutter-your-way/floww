import 'package:flutter/widgets.dart';

class TabRevealScope extends InheritedWidget {
  const TabRevealScope({super.key, required this.epoch, required super.child});

  final int epoch;

  static int epochOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabRevealScope>()?.epoch ?? 0;

  @override
  bool updateShouldNotify(TabRevealScope oldWidget) => oldWidget.epoch != epoch;
}
