import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:floww/core/workout/models/workout_history.dart';

class WorkoutStreakBandPainter extends CustomPainter {
  const WorkoutStreakBandPainter({
    required this.links,
    required this.sweep,
    required this.coolColor,
    required this.hotColor,
  });

  final List<WorkoutStreakLink> links;
  final double sweep;
  final Color coolColor;
  final Color hotColor;

  Color _colorAt(WorkoutStreakLink link) =>
      Color.lerp(coolColor, hotColor, link.heat)!;

  @override
  void paint(Canvas canvas, Size size) {
    if (links.isEmpty || sweep == 0) return;
    final cell = size.width / links.length;
    final radius = size.height / 2;

    var start = 0;
    while (start < links.length) {
      if (!links[start].isJoined) {
        start++;
        continue;
      }
      var end = start;
      while (end + 1 < links.length && links[end].joinsNext) {
        end++;
      }
      final left = (start + 0.5) * cell - radius;
      final right = (end + 0.5) * cell + radius;
      final reach = (size.width * sweep).clamp(left, right);
      if (reach - left >= size.height) {
        final band = Rect.fromLTRB(left, 0, right, size.height);
        canvas.drawRRect(
          RRect.fromLTRBR(
            left,
            0,
            sweep == 1 ? right : reach,
            size.height,
            Radius.circular(radius),
          ),
          Paint()
            ..shader = LinearGradient(
              colors: [_colorAt(links[start]), _colorAt(links[end])],
            ).createShader(band),
        );
      }
      start = end + 1;
    }
  }

  @override
  bool shouldRepaint(WorkoutStreakBandPainter oldDelegate) =>
      !listEquals(oldDelegate.links, links) ||
      oldDelegate.sweep != sweep ||
      oldDelegate.coolColor != coolColor ||
      oldDelegate.hotColor != hotColor;
}
