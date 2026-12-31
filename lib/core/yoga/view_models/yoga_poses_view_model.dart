import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/core/workout/models/exercise_view_data.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';
import 'package:floww/core/workout/view_models/move_library_view_model.dart';
import 'package:floww/core/yoga/data/yoga_postures_data.dart';
import 'package:floww/core/yoga/models/yoga_family.dart';
import 'package:floww/core/yoga/models/yoga_posture.dart';
import 'package:floww/core/yoga/models/yoga_profile.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class YogaPosesViewModel extends MoveLibraryViewModel {
  YogaPosesViewModel(this._profileOf);

  static const String showGroup = 'show';
  static const String safeOption = 'safe';
  static const String ownedOption = 'owned';

  static final ContentCache<List<YogaPosture>> _poses = ContentCache(
    () => [
      for (final pose in YogaPosturesData.all)
        if (pose.id != YogaPosturesData.suryaNamaskarId &&
            !TrainingContent.isHidden(
              TrainingContent.yoga,
              TrainingContent.postures,
              pose.id,
            ))
          pose,
    ],
  );

  final YogaProfile Function() _profileOf;

  @override
  String get searchHint => 'Search ${_poses.value.length} poses...';

  @override
  String get emptyMessage => 'No poses match these filters.';

  static List<YogaPosture> _ofFamily(YogaFamily family) => [
    for (final pose in _poses.value)
      if (pose.family == family) pose,
  ];

  @override
  List<ExerciseFocusItem> get focusItems => [
    ExerciseFocusItem(
      kind: ExerciseFocusKind.all,
      key: MoveLibraryViewModel.allKey,
      label: 'All',
      icon: AppIcons.yoga,
      isSelected: focusKey == MoveLibraryViewModel.allKey,
    ),
    for (final family in YogaFamily.values)
      if (_ofFamily(family) case final poses when poses.isNotEmpty)
        ExerciseFocusItem(
          kind: ExerciseFocusKind.category,
          key: family.name,
          label: family.shortLabel,
          icon: AppIcons.yoga,
          imageUrl: poses.first.imageUrl,
          isSelected: focusKey == family.name,
        ),
  ];

  @override
  List<MoveFilterGroup> get filterGroups => [
    MoveFilterGroup(
      id: showGroup,
      title: 'Show',
      options: [
        optionOf(
          groupId: showGroup,
          id: MoveLibraryViewModel.anyOption,
          label: 'All poses',
        ),
        optionOf(groupId: showGroup, id: safeOption, label: 'Safe for you'),
        optionOf(groupId: showGroup, id: ownedOption, label: 'Props you own'),
      ],
    ),
  ];

  bool _fitsShow(YogaPosture pose, YogaProfile profile) =>
      switch (filterOf(showGroup)) {
        safeOption => !pose.isCautionedFor(profile.cautions),
        ownedOption => pose.props.every(profile.owns),
        _ => true,
      };

  bool _fitsFocus(YogaPosture pose) =>
      focusKey == MoveLibraryViewModel.allKey || pose.family.name == focusKey;

  @override
  List<ExerciseGroupItem> get groups {
    final profile = _profileOf();
    final result = <ExerciseGroupItem>[];
    for (final family in YogaFamily.values) {
      final matches = [
        for (final pose in _ofFamily(family))
          if (_fitsFocus(pose) &&
              _fitsShow(pose, profile) &&
              matchesQuery([pose.name, pose.sanskritName, pose.summary]))
            pose,
      ];
      if (matches.isEmpty) continue;
      result.add(
        ExerciseGroupItem(
          id: family.name,
          title: family.title,
          subtitle: family.intro,
          countLabel: '${matches.length}',
          exercises: [for (final pose in matches) _rowOf(pose, profile)],
        ),
      );
    }
    return result;
  }

  static String _durationOf(int seconds) {
    if (seconds < Duration.secondsPerMinute) return '${seconds}s';
    final minutes = seconds ~/ Duration.secondsPerMinute;
    final rest = seconds % Duration.secondsPerMinute;
    return rest == 0 ? '$minutes min' : '$minutes min ${rest}s';
  }

  static String? _holdOf(YogaPosture pose) {
    if (pose.holdSeconds <= 0) return null;
    final duration = _durationOf(pose.holdSeconds);
    return pose.isPerSide ? '$duration each side' : '$duration hold';
  }

  ExerciseRowItem _rowOf(YogaPosture pose, YogaProfile profile) =>
      ExerciseRowItem(
        id: pose.id,
        name: pose.name,
        detailLabel: [
          pose.sanskritName,
          _holdOf(pose),
        ].whereType<String>().join(' · '),
        isCustom: false,
        isSaved: false,
        imageUrl: pose.imageUrl,
        badge: pose.isOptional ? 'Optional' : null,
        isCautioned: pose.isCautionedFor(profile.cautions),
      );
}
