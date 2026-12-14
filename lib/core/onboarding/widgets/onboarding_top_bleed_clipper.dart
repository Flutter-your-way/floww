import 'package:flutter/widgets.dart';

class OnboardingTopBleedClipper extends CustomClipper<Rect> {
  const OnboardingTopBleedClipper(this.bleed);

  final double bleed;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, -bleed, size.width, size.height);

  @override
  bool shouldReclip(OnboardingTopBleedClipper oldClipper) =>
      oldClipper.bleed != bleed;
}
