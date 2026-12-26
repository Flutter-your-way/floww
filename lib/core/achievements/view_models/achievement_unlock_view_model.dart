import 'package:flutter/foundation.dart';

import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/achievements/models/achievement.dart';

class AchievementUnlockViewModel extends ChangeNotifier {
  AchievementUnlockViewModel(this.achievements)
    : assert(achievements.isNotEmpty);

  final List<Achievement> achievements;

  int _index = 0;

  int get index => _index;

  int get count => achievements.length;

  bool get isFirst => _index == 0;

  bool get isLast => _index >= count - 1;

  bool get hasQueue => count > 1;

  Achievement get current => achievements[_index];

  String get headline => 'Congratulations!';

  String get praise => current.praise ?? current.category.praise;

  String get actionLabel => isLast ? 'Keep going' : 'Next badge';

  String get announcement =>
      '$headline You earned the ${current.title} badge. $praise '
      '$xpAmount $xpUnit';

  String get xpAmount => '+${NumberFormatter.grouped(current.xp)}';

  String get xpUnit => 'XP';

  bool advance() {
    if (isLast) return false;
    _index++;
    notifyListeners();
    return true;
  }
}
