import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_images.dart';
import 'package:floww/core/calisthenics/data/calisthenics_images_data.dart';
import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/workout/models/exercise_view_data.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';
import 'package:floww/core/workout/view_models/move_library_view_model.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class CalisthenicsMovesViewModel extends MoveLibraryViewModel {
  CalisthenicsMovesViewModel(this._levelOf) : super(initialFocus: levelKey);

  static const String levelKey = 'level';
  static const String gearGroup = 'gear';
  static const String levelGroup = 'level';
  static const String noGear = 'none';
  static const String yourLevelLabel = 'Your level';

  static const Set<CalCategory> _hidden = {
    CalCategory.assessment,
    CalCategory.other,
  };

  static const Map<CalCategory, String> _labels = {
    CalCategory.skill: 'Skills',
    CalCategory.prehab: 'Prehab',
    CalCategory.conditioning: 'Cardio',
  };

  static const Map<CalCategory, String> _photos = {
    CalCategory.push: AppImages.pushUp,
    CalCategory.pull: AppImages.pullUp,
    CalCategory.legs: AppImages.bodyweightSquat,
    CalCategory.core: AppImages.plank,
    CalCategory.skill: AppImages.workoutTypeCalisthenicsPhoto,
    CalCategory.prehab: AppImages.bandPullApart,
    CalCategory.mobility: AppImages.catCow,
    CalCategory.conditioning: AppImages.burpee,
  };

  static final ContentCache<List<CalExercise>> _moves = ContentCache(
    () => [
      for (final move in CalisthenicsLibrary.exercisesAll)
        if (!_hidden.contains(move.category) &&
            !TrainingContent.isHidden(
              TrainingContent.calisthenics,
              TrainingContent.exercises,
              move.id,
            ))
          move,
    ]..sort(_compare),
  );

  static final ContentCache<List<CalGear>> _gear = ContentCache(
    () => [
      for (final gear in CalGear.values)
        if (_moves.value.any(
          (move) => move.needs.any((set) => set.contains(gear)),
        ))
          gear,
    ],
  );

  final CalLevel Function() _levelOf;

  CalLevel get level => _levelOf();

  static int _rankOf(CalExercise move) {
    final minLevel = move.minLevel;
    if (minLevel != null) return minLevel.order;
    if (move.levels.isEmpty) return 0;
    return move.levels
        .map((level) => level.order)
        .reduce((a, b) => a < b ? a : b);
  }

  static int _compare(CalExercise a, CalExercise b) {
    final rank = _rankOf(a).compareTo(_rankOf(b));
    return rank != 0 ? rank : a.name.compareTo(b.name);
  }

  static String labelOf(CalCategory category) =>
      _labels[category] ?? category.label;

  @override
  String get searchHint => 'Search ${_moves.value.length} moves...';

  @override
  String get emptyMessage => focusKey == levelKey && !hasQuery
      ? 'No moves at your level match these filters.'
      : 'No moves match these filters.';

  CalCategory? get _focusCategory {
    for (final category in CalCategory.values) {
      if (category.name == focusKey) return category;
    }
    return null;
  }

  @override
  List<ExerciseFocusItem> get focusItems => [
    ExerciseFocusItem(
      kind: ExerciseFocusKind.category,
      key: levelKey,
      label: yourLevelLabel,
      icon: AppIcons.skillLevel,
      isSelected: focusKey == levelKey,
    ),
    ExerciseFocusItem(
      kind: ExerciseFocusKind.all,
      key: MoveLibraryViewModel.allKey,
      label: 'All',
      icon: AppIcons.calisthenics,
      isSelected: focusKey == MoveLibraryViewModel.allKey,
    ),
    for (final category in CalCategory.values)
      if (_moves.value.any((move) => move.category == category))
        ExerciseFocusItem(
          kind: ExerciseFocusKind.category,
          key: category.name,
          label: labelOf(category),
          icon: AppIcons.calisthenics,
          imageUrl: _photos[category],
          isSelected: focusKey == category.name,
        ),
  ];

  @override
  List<MoveFilterGroup> get filterGroups => [
    MoveFilterGroup(
      id: gearGroup,
      title: 'Equipment',
      options: [
        optionOf(
          groupId: gearGroup,
          id: MoveLibraryViewModel.anyOption,
          label: 'Any',
        ),
        optionOf(groupId: gearGroup, id: noGear, label: 'No equipment'),
        for (final gear in _gear.value)
          optionOf(groupId: gearGroup, id: gear.name, label: gear.label),
      ],
    ),
    MoveFilterGroup(
      id: levelGroup,
      title: 'Level',
      options: [
        optionOf(
          groupId: levelGroup,
          id: MoveLibraryViewModel.anyOption,
          label: 'All levels',
        ),
        for (final item in CalLevel.values)
          optionOf(
            groupId: levelGroup,
            id: item.name,
            label: CalisthenicsCopy.levelName(item),
          ),
      ],
    ),
  ];

  bool _fitsGear(CalExercise move) {
    final gear = filterOf(gearGroup);
    if (gear == MoveLibraryViewModel.anyOption) return true;
    if (gear == noGear) return move.needs.isEmpty;
    return move.needs.any((set) => set.any((item) => item.name == gear));
  }

  bool _fitsLevel(CalExercise move) {
    final picked = filterOf(levelGroup);
    if (picked == MoveLibraryViewModel.anyOption) return true;
    return move.levels.any((item) => item.name == picked);
  }

  bool _fitsFocus(CalExercise move, CalLevel level) {
    if (focusKey == levelKey) return move.levels.contains(level);
    final category = _focusCategory;
    return category == null || move.category == category;
  }

  List<CalExercise> get _visible {
    final level = this.level;
    return [
      for (final move in _moves.value)
        if (_fitsFocus(move, level) &&
            _fitsGear(move) &&
            _fitsLevel(move) &&
            matchesQuery([move.name, move.subPattern, move.muscles]))
          move,
    ];
  }

  @override
  List<ExerciseGroupItem> get groups {
    final visible = _visible;
    final level = this.level;
    final bySubPattern = _focusCategory != null;
    final buckets = <String, List<CalExercise>>{};
    final titles = <String, String>{};
    if (bySubPattern) {
      for (final move in visible) {
        buckets.putIfAbsent(move.subPattern, () => []).add(move);
        titles[move.subPattern] = move.subPattern;
      }
    } else {
      for (final category in CalCategory.values) {
        final matches = [
          for (final move in visible)
            if (move.category == category) move,
        ];
        if (matches.isEmpty) continue;
        buckets[category.name] = matches;
        titles[category.name] = labelOf(category);
      }
    }
    final entries = buckets.entries.toList();
    if (bySubPattern) {
      entries.sort((a, b) => b.value.length.compareTo(a.value.length));
    }
    return [
      for (final entry in entries)
        ExerciseGroupItem(
          id: entry.key,
          title: titles[entry.key]!,
          countLabel: '${entry.value.length}',
          exercises: [for (final move in entry.value) _rowOf(move, level)],
        ),
    ];
  }

  static String _gearLabelOf(CalExercise move) {
    if (move.needs.isEmpty) return 'No equipment';
    return move.needs
        .map((set) => set.map((gear) => gear.label).join(' or '))
        .join(' + ');
  }

  ExerciseRowItem _rowOf(CalExercise move, CalLevel level) => ExerciseRowItem(
    id: move.id,
    name: CalisthenicsCopy.readable(move.name),
    detailLabel:
        '${CalisthenicsCopy.readable(move.dose)} · ${_gearLabelOf(move)}',
    isCustom: false,
    isSaved: false,
    imageUrl: CalisthenicsImagesData.of(move.id),
    badge: focusKey != levelKey && move.levels.contains(level)
        ? yourLevelLabel
        : null,
  );
}
