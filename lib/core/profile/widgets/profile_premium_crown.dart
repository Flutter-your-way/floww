import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class ProfilePremiumCrown extends StatefulWidget {
  const ProfilePremiumCrown({super.key, required this.semanticLabel});

  final String semanticLabel;

  @override
  State<ProfilePremiumCrown> createState() => _ProfilePremiumCrownState();
}

class _ProfilePremiumCrownState extends State<ProfilePremiumCrown>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.premiumCrownPulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(_controller.value);
            final scale = 1 + (AppMotion.premiumCrownScale - 1) * t;
            final tilt = math.sin(t * math.pi * 2) * AppMotion.premiumCrownTilt;
            return Transform.rotate(
              angle: tilt,
              child: Transform.scale(scale: scale, child: child),
            );
          },
          child: const AppGlyph(AppIcons.premium, size: AppIconSizes.xl2),
        ),
      ),
    );
  }
}
