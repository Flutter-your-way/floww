import 'package:flutter/material.dart';

import 'package:floww/core/nutrition/models/food_log_method.dart';
import 'package:floww/core/nutrition/widgets/food_log_button.dart';
import 'package:floww/core/nutrition/widgets/food_log_main_circle.dart';
import 'package:floww/navigation/widgets/app_bottom_nav_bar.dart';
import 'package:floww/navigation/widgets/wave_orb_button.dart';

class FoodLogDock extends StatelessWidget {
  const FoodLogDock({
    super.key,
    required this.child,
    required this.isVisible,
    required this.bottom,
    required this.onSelected,
  });

  final Widget child;
  final bool isVisible;
  final double bottom;
  final ValueChanged<FoodLogMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (isVisible)
          Positioned(
            right:
                AppBottomNavBar.sideInset +
                (WaveOrbButton.size - FoodLogMainCircle.size) / 2,
            bottom: bottom,
            child: FoodLogButton(onSelected: onSelected),
          ),
      ],
    );
  }
}
