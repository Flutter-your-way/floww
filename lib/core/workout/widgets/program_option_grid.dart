import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/selectable_chip.dart';

class ProgramOptionGrid<T> extends StatelessWidget {
  const ProgramOptionGrid({
    super.key,
    required this.options,
    required this.columns,
    required this.onSelected,
  });

  final List<ProgramFilterItem<T>> options;
  final int columns;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < options.length; row += columns) ...[
          if (row > 0) SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = row; i < row + columns; i++) ...[
                if (i > row) SizedBox(width: AppSpacing.md),
                Expanded(
                  child: i < options.length
                      ? SelectableChip(
                          label: options[i].label,
                          isSelected: options[i].isSelected,
                          onTap: () {
                            HapticManager.selection();
                            onSelected(options[i].value);
                          },
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
