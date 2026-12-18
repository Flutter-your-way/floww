import 'package:flutter/animation.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';

class AppTimePicker {
  AppTimePicker._();

  static const double cardMaxWidth = AppSizes.s360;
  static const double dialMaxSize = AppSizes.s280;
  static const double dialLabelInset = AppSizes.s36;
  static const double dialDropRadius = AppSizes.s18;
  static const double dialLensSize = AppSizes.s44;
  static const double dialLensPressGrow = 0.16;
  static const double dialTickInset = AppSizes.s8;
  static const double dialTickMinor = AppSizes.s4;
  static const double dialTickMajor = AppSizes.s10;
  static const double dialTickWidth = 1.4;
  static const double dialTickMajorWidth = 2.2;
  static const double dialHandWidth = AppSizes.s2;
  static const double dialHubRadius = AppSizes.s4;
  static const double dialTrailWidth = AppSizes.s3;
  static const double dialRimWidth = 1.2;
  static const double dialProximitySpan = 0.5;
  static const double dialLabelMagnify = 0.3;
  static const double dialModeLabelShrink = 0.18;
  static const double dialFillOpacity = 0.06;
  static const double dialRingOpacity = 0.04;
  static const double dialTrailOpacity = 0.55;
  static const double dialTickIdleOpacity = 0.28;

  static const double segmentHeight = AppSizes.s80;
  static const double segmentGap = AppSpacing.md;
  static const double periodWidth = AppSizes.s64;
  static const double digitFontSize = AppSizes.s48;
  static const double buttonHeight = AppSizes.s52;
  static const double activeBorderWidth = 1.4;
  static const double colonDot = AppSizes.s6;

  static const SpringDescription handSpring = SpringDescription(
    mass: 1,
    stiffness: 260,
    damping: 17,
  );
  static const double handIntroSweep = 1.4;
  static const Duration modeSwitch = Duration(milliseconds: 420);
  static const Curve modeCurve = Curves.easeOutBack;
  static const Duration digitRoll = Duration(milliseconds: 320);
  static const Curve digitCurve = Curves.easeOutCubic;
  static const Duration press = Duration(milliseconds: 200);
  static const Duration periodSlide = Duration(milliseconds: 380);
  static const Curve periodCurve = Cubic(0.2, 1.4, 0.4, 1);
  static const Duration autoAdvanceDelay = Duration(milliseconds: 180);

  static const int earlyMorningFrom = 4;
  static const int morningFrom = 7;
  static const int afternoonFrom = 12;
  static const int eveningFrom = 17;
  static const int nightFrom = 21;
}
