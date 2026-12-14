import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';
import 'package:floww/core/workout/views/move_filter_sheet.dart';
import 'package:floww/core/workout/widgets/library_guide_rail.dart';
import 'package:floww/core/workout/widgets/move_library_layout.dart';
import 'package:floww/core/yoga/models/yoga_library_guide.dart';
import 'package:floww/core/yoga/view_models/yoga_poses_view_model.dart';

class YogaLibrarySection extends StatelessWidget {
  const YogaLibrarySection({
    super.key,
    required this.guides,
    required this.onOpenGuide,
    required this.onOpenPose,
  });

  final List<LibraryGuideItem<YogaLibraryGuide>> guides;
  final ValueChanged<YogaLibraryGuide> onOpenGuide;
  final ValueChanged<String> onOpenPose;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<YogaPosesViewModel>();
    final filters = viewModel.activeFilters;

    return MoveLibraryLayout(
      header: LibraryGuideRail<YogaLibraryGuide>(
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
      onOpen: onOpenPose,
      fallbackIcon: AppIcons.yoga,
    );
  }
}
