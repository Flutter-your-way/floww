import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/entities/exercise_video_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/services/exercise_video_service.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/core/workout/view_models/active_workout_view_model.dart';
import 'package:floww/core/yoga/data/yoga_module_data.dart';
import 'package:floww/core/yoga/data/yoga_postures_data.dart';
import 'package:floww/core/yoga/models/surya_namaskar_step.dart';
import 'package:floww/core/yoga/models/yoga_class_section.dart';
import 'package:floww/core/yoga/models/yoga_class_view_data.dart';
import 'package:floww/core/yoga/models/yoga_posture.dart';
import 'package:floww/core/yoga/models/yoga_profile.dart';
import 'package:floww/core/yoga/services/yoga_course_service.dart';

class YogaClassViewModel extends ChangeNotifier {
  YogaClassViewModel(
    this._workout,
    this._courseService, {
    ExerciseVideoService? videoService,
    DateTime Function()? now,
  }) : _videoService = videoService ?? ExerciseVideoService(),
       _now = now ?? DateTime.now {
    _workout.addListener(_onWorkoutChanged);
    _timer = Timer.periodic(_tick, (_) => _onTick());
    unawaited(_loadProfile());
    _sync();
  }

  static const Duration _tick = Duration(milliseconds: 250);
  static const int _minLoggedSeconds = 1;
  static const int _pairedSides = 2;

  final ActiveWorkoutViewModel _workout;
  final YogaCourseService _courseService;
  final ExerciseVideoService _videoService;
  final Map<String, ExerciseVideo?> _videos = {};
  final Set<String> _loadingVideos = {};
  final DateTime Function() _now;
  final StreamController<void> _holdEnded = StreamController<void>.broadcast();

  Timer? _timer;
  YogaProfile _profile = YogaProfile.standard;
  String? _holdKey;
  String? _alertedKey;
  DateTime? _holdEndsAt;
  int _holdTotal = 0;
  int _holdRemaining = 0;
  bool _disposed = false;

  Stream<void> get holdEnded => _holdEnded.stream;

  YogaProfile get profile => _profile;

  List<SuryaNamaskarStep> get _suryaSteps => [
    for (final step in YogaModuleData.suryaSteps)
      if (!step.isSkippedFor(_profile.cautions)) step,
  ];

  Future<void> _loadProfile() async {
    _profile = await _courseService.loadProfile();
    notifyListeners();
  }

  void _onWorkoutChanged() {
    _sync();
    notifyListeners();
  }

  String? _keyOf(WorkoutEntryEntity? entry) =>
      entry == null ? null : '${entry.id}:${entry.sets.length}';

  bool _sync() {
    final entry = _workout.currentEntry;
    final key = _keyOf(entry);
    if (key == _holdKey) return false;
    _holdKey = key;
    _holdTotal = entry?.targetReps ?? 0;
    _holdRemaining = _holdTotal;
    _holdEndsAt = null;
    return true;
  }

  bool get _isRunning =>
      !_workout.isLoading &&
      !_workout.isFinishing &&
      !_workout.isFinished &&
      !_workout.isResting &&
      !_workout.isPaused &&
      _workout.currentEntry != null;

  void _onTick() {
    final changed = _sync();
    if (!_isRunning) {
      _holdEndsAt = null;
      if (changed) notifyListeners();
      return;
    }
    final now = _now();
    final endsAt = _holdEndsAt ??= now.add(Duration(seconds: _holdRemaining));
    final remaining = math.max(
      0,
      (endsAt.difference(now).inMilliseconds / Duration.millisecondsPerSecond)
          .ceil(),
    );
    if (remaining == _holdRemaining && remaining > 0 && !changed) return;
    _holdRemaining = remaining;
    if (remaining == 0) _finishHold();
    notifyListeners();
  }

  void _finishHold() {
    final key = _holdKey;
    if (key != _alertedKey) {
      _alertedKey = key;
      _holdEnded.add(null);
    }
    _completeHold();
  }

  void _completeHold() {
    final elapsed = math.max(_minLoggedSeconds, _holdTotal - _holdRemaining);
    _workout.completeTimedSet(elapsed);
    _sync();
  }

  void next() {
    if (_workout.isResting) {
      _workout.skipRest();
      return;
    }
    if (_workout.currentEntry == null) return;
    _completeHold();
    notifyListeners();
  }

  void togglePause() => _workout.togglePause();

  void skipPose() => _workout.skipExercise();

  YogaClassItem? get item {
    final entry = _workout.currentEntry;
    if (entry == null) return null;
    final posture = YogaPosturesData.byId(entry.exerciseId);
    if (posture == null) return null;
    final entries = _workout.entries;
    final section =
        YogaClassSection.ofEntryId(entry.id) ?? YogaClassSection.standing;
    final index = entries.indexOf(entry);
    final order = _orderOf(entries);
    final isTransition = _workout.isResting;
    final elapsed = _holdTotal - _holdRemaining;
    final step = _stepOf(entry, elapsed);

    return YogaClassItem(
      postureId: posture.id,
      sectionFills: _fillsOf(entries, order),
      sectionTitle: section.title,
      sectionRange: section.rangeLabel,
      poseName: posture.name,
      sanskritName: posture.sanskritName,
      imageUrl: posture.imageUrl,
      video: _videoOf(posture),
      isVideoLoading: _loadingVideos.contains(posture.id),
      repeatLabel: _repeatLabelOf(entry, posture, _currentSet(entry)),
      holdLabel: NumberFormatter.clock(math.max(0, _holdRemaining)),
      holdTargetLabel: NumberFormatter.duration(_holdTotal),
      holdProgress: _holdTotal == 0 ? 0 : elapsed / _holdTotal,
      isTransition: isTransition,
      transitionLabel: '${_workout.restRemaining}',
      nextUpLabel: _nextUpLabelOf(entry, posture, entries, index, isTransition),
      nextUp: _nextUpOf(entry, posture, entries, index),
      guidance: _guidanceOf(posture),
      progress: _progressOf(entries),
      poseCounterLabel:
          '${section.title} · ${order.indexOf(section) + 1} of ${order.length}',
      sectionLabel: 'Pose ${index + 1} of ${entries.length}',
      primaryLabel: isTransition ? 'Begin Now' : 'Next',
      isPaused: _workout.isPaused,
      step: step,
    );
  }

  List<YogaClassSection> _orderOf(List<WorkoutEntryEntity> entries) {
    final order = <YogaClassSection>[];
    for (final entry in entries) {
      final section = YogaClassSection.ofEntryId(entry.id);
      if (section != null && !order.contains(section)) order.add(section);
    }
    return order;
  }

  List<double> _fillsOf(
    List<WorkoutEntryEntity> entries,
    List<YogaClassSection> order,
  ) => [
    for (final section in order)
      _progressOf([
        for (final entry in entries)
          if (YogaClassSection.ofEntryId(entry.id) == section) entry,
      ]),
  ];

  YogaStepItem? _stepOf(WorkoutEntryEntity entry, int elapsed) {
    if (entry.exerciseId != YogaPosturesData.suryaNamaskarId) return null;
    final steps = _suryaSteps;
    if (steps.isEmpty || _holdTotal == 0) return null;
    final index = math.min(
      steps.length - 1,
      elapsed * steps.length ~/ _holdTotal,
    );
    final step = steps[index];
    return YogaStepItem(
      position: index + 1,
      count: steps.length,
      counterLabel: 'Step ${index + 1} of ${steps.length}',
      title: step.title,
      instruction: step.instruction,
    );
  }

  int _currentSet(WorkoutEntryEntity entry) =>
      math.min(entry.workingSetCount + 1, entry.targetSets);

  String _repeatLabelOf(
    WorkoutEntryEntity entry,
    YogaPosture posture,
    int set,
  ) {
    if (posture.isPerSide) {
      final side = set.isOdd ? 'Right side' : 'Left side';
      final pairs = entry.targetSets ~/ _pairedSides;
      return pairs > 1
          ? '$side · ${(set + 1) ~/ _pairedSides} of $pairs'
          : side;
    }
    if (entry.targetSets > 1) return 'Round $set of ${entry.targetSets}';
    return 'Hold';
  }

  String _nextUpLabelOf(
    WorkoutEntryEntity entry,
    YogaPosture posture,
    List<WorkoutEntryEntity> entries,
    int index,
    bool isTransition,
  ) {
    final current = _currentSet(entry);
    if (isTransition) {
      return 'Up next: ${posture.name} · '
          '${_repeatLabelOf(entry, posture, current)}';
    }
    if (current < entry.targetSets) {
      return 'Up next: ${posture.name} · '
          '${_repeatLabelOf(entry, posture, current + 1)}';
    }
    for (var next = index + 1; next < entries.length; next++) {
      final candidate = entries[next];
      if (candidate.isDone) continue;
      final nextPosture = YogaPosturesData.byId(candidate.exerciseId);
      return 'Up next: ${nextPosture?.name ?? candidate.name}';
    }
    return 'Final pose';
  }

  ExerciseVideo? _videoOf(YogaPosture posture) {
    final id = posture.id;
    if (_videos.containsKey(id)) return _videos[id];
    _videos[id] = null;
    _loadingVideos.add(id);
    unawaited(_loadVideo(posture));
    return null;
  }

  Future<void> _loadVideo(YogaPosture posture) async {
    final video = await _videoService.find(
      kind: ExerciseVideoKind.yoga,
      queries: [posture.name, ?posture.sanskritName],
      exerciseId: posture.id,
      screen: ExerciseVideoScreen.yogaClass,
    );
    _loadingVideos.remove(posture.id);
    if (_disposed) return;
    _videos[posture.id] = video;
    notifyListeners();
  }

  YogaNextUpItem? _nextUpOf(
    WorkoutEntryEntity entry,
    YogaPosture posture,
    List<WorkoutEntryEntity> entries,
    int index,
  ) {
    final current = _currentSet(entry);
    if (current < entry.targetSets) {
      return YogaNextUpItem(
        title: posture.name,
        detail: _repeatLabelOf(entry, posture, current + 1),
        imageUrl: posture.imageUrl,
      );
    }
    for (var next = index + 1; next < entries.length; next++) {
      final candidate = entries[next];
      if (candidate.isDone) continue;
      final nextPosture = YogaPosturesData.byId(candidate.exerciseId);
      final section = YogaClassSection.ofEntryId(candidate.id);
      final hold = 'Hold ${NumberFormatter.duration(candidate.targetReps)}';
      return YogaNextUpItem(
        title: nextPosture?.name ?? candidate.name,
        detail: section == null ? hold : '$hold · ${section.title}',
        imageUrl: nextPosture?.imageUrl,
      );
    }
    return null;
  }

  List<YogaGuidanceItem> _guidanceOf(YogaPosture posture) {
    final modification = _modificationOf(posture);
    return [
      YogaGuidanceItem(
        icon: AppIcons.respRate,
        label: 'Breath',
        text: posture.breathCues.first,
      ),
      YogaGuidanceItem(
        icon: AppIcons.stretch,
        label: 'Alignment',
        text: posture.alignmentCues.first,
      ),
      if (modification != null)
        YogaGuidanceItem(
          icon: AppIcons.shield,
          label: 'Your modification',
          text: modification,
        ),
    ];
  }

  double _progressOf(List<WorkoutEntryEntity> entries) {
    var planned = 0;
    var logged = 0;
    for (final entry in entries) {
      planned += entry.targetSets;
      logged += entry.isSkipped
          ? entry.targetSets
          : math.min(entry.workingSetCount, entry.targetSets);
    }
    return planned == 0 ? 0 : logged / planned;
  }

  String? _modificationOf(YogaPosture posture) {
    for (final modification in posture.modifications) {
      final caution = modification.caution;
      if (caution != null && _profile.cautions.contains(caution)) {
        return modification.text;
      }
    }
    return null;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _workout.removeListener(_onWorkoutChanged);
    _holdEnded.close();
    super.dispose();
  }
}
