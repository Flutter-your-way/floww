import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/core/calisthenics/models/cal_library_view_data.dart';
import 'package:floww/core/calisthenics/view_models/calisthenics_moves_view_model.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';
import 'package:floww/core/workout/views/move_filter_sheet.dart';
import 'package:floww/core/workout/widgets/library_guide_rail.dart';
import 'package:floww/core/workout/widgets/move_library_layout.dart';

class CalisthenicsLibrarySection extends StatelessWidget {
  const CalisthenicsLibrarySection({
    super.key,
    required this.guides,
    required this.onOpenGuide,
    required this.onOpenMove,
  });

  final List<LibraryGuideItem<CalHubSection>> guides;
  final ValueChanged<CalHubSection> onOpenGuide;
  final ValueChanged<String> onOpenMove;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CalisthenicsMovesViewModel>();
    final filters = viewModel.activeFilters;

    return MoveLibraryLayout(
      header: LibraryGuideRail<CalHubSection>(
        label: 'Guides',
        items: guides,
        onOpen: onOpenGuide,
      ),
      searchHint: viewModel.searchHint,
      onSearch: viewModel.search,
      filterCount: viewModel.filterCount,
      onFilter: () =>
          MoveFilterSheet.show(context: context, viewModel: viewModel),
      focusItems: viewModel.focusItems,
      onSelectFocus: viewModel.selectFocus,
      activeFilterLabels: [for (final filter in filters) filter.label],
      onClearFilter: (index) => viewModel.clearFilter(filters[index].groupId),
      groups: viewModel.groups,
      emptyMessage: viewModel.emptyMessage,
      onOpen: onOpenMove,
      fallbackIcon: AppIcons.calisthenics,
    );
  }
}
