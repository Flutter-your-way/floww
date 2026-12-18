import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/app_pop_reveal.dart';
import 'package:floww/core/workout/models/exercise_view_data.dart';
import 'package:floww/core/workout/widgets/exercise_focus_rail.dart';
import 'package:floww/core/workout/widgets/exercise_group_block.dart';
import 'package:floww/core/workout/widgets/exercise_search_bar.dart';
import 'package:floww/core/workout/widgets/selectable_chip.dart';

class MoveLibraryLayout extends StatelessWidget {
  const MoveLibraryLayout({
    super.key,
    required this.searchHint,
    required this.onSearch,
    required this.focusItems,
    required this.onSelectFocus,
    required this.activeFilterLabels,
    required this.onClearFilter,
    required this.groups,
    required this.emptyMessage,
    required this.onOpen,
    this.header,
    this.filterCount = 0,
    this.onFilter,
    this.onCreate,
    this.onToggleSaved,
    this.isLoading = false,
    this.fallbackIcon = AppIcons.workouts,
  });

  final Widget? header;
  final String searchHint;
  final ValueChanged<String> onSearch;
  final int filterCount;
  final VoidCallback? onFilter;
  final VoidCallback? onCreate;
  final List<ExerciseFocusItem> focusItems;
  final ValueChanged<ExerciseFocusItem> onSelectFocus;
  final List<String> activeFilterLabels;
  final ValueChanged<int> onClearFilter;
  final List<ExerciseGroupItem> groups;
  final String emptyMessage;
  final bool isLoading;
  final ValueChanged<String> onOpen;
  final ValueChanged<String>? onToggleSaved;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    final onToggleSaved = this.onToggleSaved;
    final focusKey = [
      for (final item in focusItems)
        if (item.isSelected) item.label,
    ].join();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[header, SizedBox(height: AppSpacing.xl3)],
        ExerciseSearchBar(
          hint: searchHint,
          onChanged: onSearch,
          filterCount: filterCount,
          onFilter: onFilter,
          onCreate: onCreate,
        ),
        SizedBox(height: AppSpacing.xl2),
        ExerciseFocusRail(
          items: focusItems,
          onSelect: (item) {
            HapticManager.selection();
            onSelectFocus(item);
          },
        ),
        if (activeFilterLabels.isNotEmpty) ...[
          SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (var i = 0; i < activeFilterLabels.length; i++)
                SelectableChip(
                  label: activeFilterLabels[i],
                  isSelected: true,
                  trailingIcon: AppIcons.close,
                  onTap: () {
                    HapticManager.selection();
                    onClearFilter(i);
                  },
                ),
            ],
          ),
        ],
        SizedBox(height: AppSpacing.xl3),
        if (groups.isEmpty && !isLoading)
          Text(
            emptyMessage,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        for (var i = 0; i < groups.length; i++) ...[
          if (i > 0) SizedBox(height: AppSpacing.xl3),
          AppPopReveal(
            key: ValueKey('$focusKey/${groups[i].id}'),
            appearOnMount: true,
            child: ExerciseGroupBlock(
              group: groups[i],
              fallbackIcon: fallbackIcon,
              onOpenExercise: onOpen,
              onToggleSaved: onToggleSaved == null
                  ? null
                  : (id) {
                      HapticManager.selection();
                      onToggleSaved(id);
                    },
            ),
          ),
        ],
      ],
    );
  }
}
