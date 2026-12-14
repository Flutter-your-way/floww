import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/widgets/images/image_precacher.dart';
import 'package:floww/core/workout/view_models/exercise_library_view_model.dart';
import 'package:floww/core/workout/views/create_exercise_sheet.dart';
import 'package:floww/core/workout/views/exercise_detail_sheet.dart';
import 'package:floww/core/workout/views/exercise_filter_sheet.dart';
import 'package:floww/core/workout/widgets/move_library_layout.dart';

class ExerciseLibrarySection extends StatelessWidget {
  const ExerciseLibrarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExerciseLibraryViewModel>(
      builder: (context, viewModel, child) {
        final filters = viewModel.activeFilters;

        return ImagePrecacher(
          urls: viewModel.previewImageUrls,
          child: MoveLibraryLayout(
            searchHint: viewModel.searchHint,
            onSearch: viewModel.search,
            filterCount: viewModel.filterCount,
            onFilter: () => ExerciseFilterSheet.show(
              context: context,
              viewModel: viewModel,
            ),
            onCreate: () => CreateExerciseSheet.show(
              context: context,
              viewModel: viewModel,
            ),
            focusItems: viewModel.focusItems,
            onSelectFocus: viewModel.selectFocus,
            activeFilterLabels: [for (final filter in filters) filter.label],
            onClearFilter: (index) =>
                viewModel.clearFilter(filters[index].kind),
            groups: viewModel.groups,
            emptyMessage: viewModel.emptyMessage,
            isLoading: viewModel.isLoading,
            onOpen: (id) => ExerciseDetailSheet.show(
              context: context,
              viewModel: viewModel,
              exerciseId: id,
            ),
            onToggleSaved: viewModel.toggleSaved,
          ),
        );
      },
    );
  }
}
