import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/core/premium/widgets/premium_savings_line.dart';

class PremiumSavingsReserve extends StatelessWidget {
  const PremiumSavingsReserve({super.key, required this.active});

  static const String _placeholder = ' ';

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.paywallSwitch,
      curve: AppMotion.paywallSwitchCurve,
      alignment: Alignment.topCenter,
      child: active
          ? const Visibility(
              visible: false,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: PremiumSavingsLine(label: _placeholder),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}
