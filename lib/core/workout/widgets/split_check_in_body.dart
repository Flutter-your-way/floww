import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/chips/check_in_option_group.dart';

class SplitCheckInBody extends StatelessWidget {
  const SplitCheckInBody({
    super.key,
    required this.splitTitle,
    required this.splits,
    required this.selectedSplit,
    required this.onSplit,
    required this.musclesTitle,
    required this.muscles,
    required this.selectedMuscles,
    required this.onMuscle,
  });

  final String splitTitle;
  final List<String> splits;
  final String selectedSplit;
  final ValueChanged<String> onSplit;
  final String musclesTitle;
  final List<String> muscles;
  final Set<String> selectedMuscles;
  final ValueChanged<String> onMuscle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckInOptionGroup<String>(
          title: splitTitle,
          options: splits,
          labelOf: (option) => option,
          selected: selectedSplit,
          onSelected: onSplit,
        ),
        SizedBox(height: AppSpacing.lg),
        CheckInOptionGroup<String>(
          title: musclesTitle,
          options: muscles,
          labelOf: (option) => option,
          selected: null,
          isSelected: selectedMuscles.contains,
          onSelected: onMuscle,
        ),
      ],
    );
  }
}
