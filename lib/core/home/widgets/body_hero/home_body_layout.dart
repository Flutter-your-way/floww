import 'dart:math' as math;
import 'dart:ui';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/core/home/models/home_body_view_data.dart';

class HomeBodyLayout {
  HomeBodyLayout(this.width);

  static const double floorInset = AppSpacing.lg;
  static const double pinHeight = AppSizes.s36;
  static const double _bodyTop = AppSizes.s18;
  static const double _bodyWidth = 161;
  static const double _bodyAspect = 397 / 161;
  static const double _bodyShare = 0.46;
  static const double _turnEase = 0.04;
  static final double _turnFull = math.sqrt(1 + _turnEase);
  static const double _scoreInset = AppSizes.s18;

  final double width;

  late final Rect body = _bodyRect();

  Rect _bodyRect() {
    final bodyWidth = math.min(_bodyWidth, width * _bodyShare);
    return Rect.fromLTWH(
      (width - bodyWidth) / 2,
      _bodyTop,
      bodyWidth,
      bodyWidth * _bodyAspect,
    );
  }

  double get height => body.bottom + AppSpacing.lg;

  Offset get floor => Offset(body.center.dx, body.bottom - floorInset);

  double get scoreWidth => body.center.dx - _scoreInset;

  double get meterWidth => body.left;

  double get noteWidth => body.left + AppSpacing.lg;

  Offset dotOf(HomeBodyPin pin) {
    final (x, y) = switch (pin) {
      HomeBodyPin.sleep => (0.495, 0.056),
      HomeBodyPin.hrv => (0.583, 0.248),
      HomeBodyPin.calories => (0.495, 0.409),
      HomeBodyPin.steps => (0.638, 0.802),
      HomeBodyPin.recovery => (0.379, 0.605),
    };
    return body.topLeft + Offset(body.width * x, body.height * y);
  }

  double dotShiftOf(HomeBodyPin pin, double yaw) {
    final facing = math.cos(yaw);
    final spread = math.sqrt(facing * facing + _turnEase) / _turnFull;
    return (dotOf(pin).dx - body.center.dx) * (spread - 1);
  }

  double pinCenterOf(HomeBodyPin pin) {
    final share = switch (pin) {
      HomeBodyPin.sleep => 0.052,
      HomeBodyPin.hrv => 0.248,
      HomeBodyPin.calories => 0.445,
      HomeBodyPin.steps => 0.802,
      HomeBodyPin.recovery => 0.685,
    };
    return body.top + body.height * share;
  }

  bool isLeft(HomeBodyPin pin) => pin == HomeBodyPin.recovery;
}
