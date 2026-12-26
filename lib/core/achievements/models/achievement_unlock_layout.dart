import 'dart:math' as math;
import 'dart:ui';

class AchievementUnlockLayout {
  const AchievementUnlockLayout({required this.center, required this.medal});

  factory AchievementUnlockLayout.of(Size size) => AchievementUnlockLayout(
    center: Offset(size.width / 2, size.height * centerY),
    medal: math.min(
      size.width * _medalWidthRatio,
      size.height * _medalHeightRatio,
    ),
  );

  static const double centerY = 0.36;
  static const double _medalWidthRatio = 0.58;
  static const double _medalHeightRatio = 0.29;

  final Offset center;
  final double medal;

  Rect get medalRect =>
      Rect.fromCenter(center: center, width: medal, height: medal);
}
