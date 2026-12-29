import 'package:flutter/widgets.dart';

import 'package:floww/config/constants/app_icons.dart';

enum FoodLogMethod {
  scan('AI Food Scan', 'Snap your meal, get the numbers', AppIcons.camera),
  describe('Log with AI', 'Type what you ate', AppIcons.insight),
  create('Create Food', 'Add your own', AppIcons.edit);

  const FoodLogMethod(this.label, this.caption, this.icon);

  final String label;
  final String caption;
  final IconData icon;
}
