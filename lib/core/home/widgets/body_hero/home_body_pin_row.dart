import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/home/models/home_body_view_data.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_layout.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_pin_chip.dart';

class HomeBodyPinRow extends StatelessWidget {
  const HomeBodyPinRow({
    super.key,
    required this.data,
    required this.isLeft,
    required this.dotRise,
    required this.intro,
    required this.order,
    required this.yaw,
    required this.shiftOf,
    this.onTap,
  });

  final HomeBodyPinData data;
  final bool isLeft;
  final double dotRise;
  final Animation<double> intro;
  final int order;
  final ValueListenable<double> yaw;
  final double Function(double yaw) shiftOf;
  final VoidCallback? onTap;

  Animation<double> _phase(double lag) {
    final start =
        AppMotion.bodyHeroMarkStart + order * AppMotion.bodyHeroMarkStep + lag;
    final end = (start + AppMotion.bodyHeroMarkSpan).clamp(0.0, 1.0);
    return intro.drive(
      CurveTween(curve: Interval(start, end, curve: AppMotion.enter)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chipIn = _phase(AppMotion.bodyHeroPinLag);
    final line = Expanded(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            size: const Size.fromHeight(HomeBodyLayout.pinHeight),
            painter: _ConnectorPainter(
              color: context.colors.bodyMarker,
              isLeft: isLeft,
              dotRise: dotRise,
              progress: _phase(0),
              yaw: yaw,
              shiftOf: shiftOf,
            ),
          ),
        ),
      ),
    );
    final chip = FadeTransition(
      opacity: chipIn,
      child: ScaleTransition(
        scale: chipIn.drive(Tween(begin: AppMotion.bodyHeroStartScale, end: 1)),
        alignment: isLeft ? Alignment.centerRight : Alignment.centerLeft,
        child: RepaintBoundary(
          child: HomeBodyPinChip(data: data, onTap: onTap),
        ),
      ),
    );

    return Row(children: isLeft ? [chip, line] : [line, chip]);
  }
}

class _ConnectorPainter extends CustomPainter {
  _ConnectorPainter({
    required this.color,
    required this.isLeft,
    required this.dotRise,
    required this.progress,
    required this.yaw,
    required this.shiftOf,
  }) : super(repaint: Listenable.merge([progress, yaw]));

  static const double _spacing = 5.2;
  static const double _bead = 2.2;
  static const double _sparkBead = 3.2;
  static const int _sparkBeads = 4;
  static const double _core = 2.4;
  static const double _ring = 5.5;
  static const double _dock = 2;
  static const double _bend = 0.5;
  static const int _segments = 28;
  static const int _stepsPerTurn = 72;
  static const int _sparksPerTurn = 4;
  static const double _lineFade = 0.5;
  static const double _tailFade = 0.2;

  final Color color;
  final bool isLeft;
  final double dotRise;
  final Animation<double> progress;
  final ValueListenable<double> yaw;
  final double Function(double yaw) shiftOf;

  final Float32List _curve = Float32List((_segments + 1) * 2);
  final Float32List _lengths = Float32List(_segments + 1);

  double _trace(Offset from, Offset to) {
    final reach = (to.dx - from.dx) * _bend;
    var length = 0.0;
    for (var s = 0; s <= _segments; s++) {
      final t = s / _segments;
      final u = 1 - t;
      final a = u * u * u;
      final b = 3 * u * u * t;
      final c = 3 * u * t * t;
      final d = t * t * t;
      final x =
          a * from.dx + b * (from.dx + reach) + c * (to.dx - reach) + d * to.dx;
      final y = (a + b) * from.dy + (c + d) * to.dy;
      if (s > 0) {
        final dx = x - _curve[s * 2 - 2];
        final dy = y - _curve[s * 2 - 1];
        length += math.sqrt(dx * dx + dy * dy);
      }
      _curve[s * 2] = x;
      _curve[s * 2 + 1] = y;
      _lengths[s] = length;
    }
    return length;
  }

  Float32List _beads(double first, double last) {
    final count = last < first ? 0 : ((last - first) / _spacing).floor() + 1;
    final points = Float32List(count * 2);
    var segment = 1;
    for (var n = 0; n < count; n++) {
      final at = first + n * _spacing;
      while (segment < _segments && _lengths[segment] < at) {
        segment++;
      }
      final start = _lengths[segment - 1];
      final span = _lengths[segment] - start;
      final t = span <= 0 ? 0.0 : (at - start) / span;
      final i = segment * 2;
      points[n * 2] = _curve[i - 2] + (_curve[i] - _curve[i - 2]) * t;
      points[n * 2 + 1] = _curve[i - 1] + (_curve[i + 1] - _curve[i - 1]) * t;
    }
    return points;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0) return;
    final middle = size.height / 2;
    final turn = yaw.value;
    final dot = Offset(
      (isLeft ? size.width : 0) + shiftOf(turn),
      middle + dotRise,
    );
    final end = Offset(isLeft ? 0 : size.width, middle);
    final direction = isLeft ? -1.0 : 1.0;
    final start = dot.translate(_ring * direction, 0);

    if ((end.dx - start.dx) * direction > _spacing) {
      final length = _trace(start, end);
      final reach = length * t;
      final turns = turn / (math.pi * 2);
      final flow = (turns * _stepsPerTurn) % 1 * _spacing;
      final line = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = _bead
        ..shader = LinearGradient(
          begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
          end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
          colors: [
            color.withValues(alpha: _lineFade),
            color.withValues(alpha: _tailFade),
          ],
        ).createShader(Rect.fromPoints(start, end).inflate(_bead));
      canvas.drawRawPoints(PointMode.points, _beads(flow, reach), line);

      if (t >= 1) {
        final travel = length + _sparkBeads * _spacing;
        final head = (turns * _sparksPerTurn) % 1 * travel;
        final first =
            ((head - flow) / _spacing).floorToDouble() * _spacing + flow;
        final spark = Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = _sparkBead;
        for (var n = 0; n < _sparkBeads; n++) {
          final at = first - n * _spacing;
          if (at < 0 || at > length) continue;
          spark.color = color.withValues(
            alpha: _lineFade * (1 - n / _sparkBeads),
          );
          canvas.drawRawPoints(PointMode.points, _beads(at, at), spark);
        }
        canvas.drawCircle(
          end,
          _dock,
          Paint()..color = color.withValues(alpha: _lineFade),
        );
      }
    }

    canvas
      ..drawCircle(
        dot,
        _ring * t,
        Paint()..color = color.withValues(alpha: AppOpacity.disabled * t),
      )
      ..drawCircle(
        dot,
        _ring * t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.s1
          ..color = color.withValues(alpha: AppOpacity.mutedIcon * t),
      )
      ..drawCircle(dot, _core * t, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ConnectorPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.isLeft != isLeft ||
      oldDelegate.dotRise != dotRise ||
      oldDelegate.progress != progress ||
      oldDelegate.yaw != yaw ||
      oldDelegate.shiftOf != shiftOf;
}
