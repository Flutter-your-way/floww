import 'package:flutter/foundation.dart';

import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_emoji.dart';
import 'package:floww/core/habits/view_models/habit_labels.dart';

class HabitLookViewModel extends ChangeNotifier {
  HabitLookViewModel({
    this._icon = HabitIconKind.clipboard,
    this._color,
    this._emoji,
  });

  HabitIconKind _icon;
  HabitColorKind? _color;
  String? _emoji;

  HabitIconKind get icon => _icon;

  HabitColorKind? get color => _color;

  String? get emoji => _emoji;

  String get iconLabel => 'Icon';

  String get emojiHint => 'Pick an emoji on your keyboard';

  String get emojiCaption => 'Emoji';

  String get emojiLabel => _emoji == null
      ? 'Use an emoji from your keyboard'
      : 'Emoji $_emoji, tap to change';

  String get colorLabel => 'Color';

  String get autoColorLabel => 'Auto';

  List<HabitIconKind> get icons => HabitIconKind.values;

  List<HabitColorKind?> get colors => const [null, ...HabitColorKind.values];

  int get iconOptionCount => icons.length + 1;

  int get iconOptionIndex => _emoji == null ? icons.indexOf(_icon) + 1 : 0;

  int get colorIndex => colors.indexOf(_color);

  String labelOfIcon(HabitIconKind icon) => HabitLabels.kind(icon);

  String labelOfColor(HabitColorKind? color) =>
      color == null ? 'Original icon colors' : HabitLabels.kind(color);

  bool isSelected(HabitIconKind icon) => _emoji == null && icon == _icon;

  void selectIcon(HabitIconKind icon) {
    if (isSelected(icon)) return;
    _icon = icon;
    _emoji = null;
    notifyListeners();
  }

  bool enterEmoji(String input) {
    final emoji = HabitEmoji.lastIn(input);
    if (emoji == null) return false;
    if (emoji == _emoji) return true;
    _emoji = emoji;
    notifyListeners();
    return true;
  }

  void selectColor(HabitColorKind? color) {
    if (color == _color) return;
    _color = color;
    notifyListeners();
  }
}
