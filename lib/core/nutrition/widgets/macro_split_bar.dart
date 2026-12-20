import 'package:flutter/material.dart';
import 'package:floww/core/nutrition/widgets/nutrition_colors.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/nutrition/models/macro_nutrient.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';

class MacroSplitBar extends StatelessWidget {
  const MacroSplitBar({
    super.key,
    required this.shares,
    this.height = AppSizes.s8,
  });

  static const int _flexResolution = 1000;

  final List<MacroShare> shares;
  final double height;

  static List<MacroShare> _visibleOf(List<MacroShare> shares) =>
      shares.where((item) => item.share > 0).toList();

  static int _flexOf(MacroShare item) =>
      (item.share * _flexResolution).round().clamp(1, _flexResolution);

  static double startOf(
    MacroNutrient macro,
    List<MacroShare> shares,
    double width,
  ) {
    final visible = _visibleOf(shares);
    final index = visible.indexWhere((item) => item.macro == macro);
    if (index <= 0) return 0;
    final total = visible.fold<int>(0, (sum, item) => sum + _flexOf(item));
    final before = visible
        .take(index)
        .fold<int>(0, (sum, item) => sum + _flexOf(item));
    final barWidth = width - AppSpacing.xxs * (visible.length - 1);
    return barWidth * before / total + AppSpacing.xxs * index;
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleOf(shares);
    if (visible.isEmpty) return AppProgressBar(progress: 0, height: height);

    return SizedBox(
      height: height,
      child: Row(
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) SizedBox(width: AppSpacing.xxs),
            Expanded(
              flex: _flexOf(visible[i]),
              child: AppProgressBar(
                progress: 1,
                height: height,
                gradient: visible[i].macro.fillOf(context),
                animated: true,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
