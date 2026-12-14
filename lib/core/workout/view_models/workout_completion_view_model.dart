import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/utils/formatters/number_formatter.dart';
import 'package:floww/config/utils/share/instagram_stories_service.dart';
import 'package:floww/config/utils/share/share_service.dart';
import 'package:floww/core/nutrition/services/food_camera_service.dart';
import 'package:floww/core/nutrition/services/photo_library_service.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/workout/models/session_rating.dart';
import 'package:floww/core/workout/models/workout_completion.dart';
import 'package:floww/core/workout/services/session_dose.dart';
import 'package:floww/core/workout/models/workout_completion_view_data.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/services/workout_metrics.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/config/constants/app_icons.dart';

typedef ShareCardCapture = Future<Uint8List> Function();

class WorkoutCompletionViewModel extends ChangeNotifier {
  WorkoutCompletionViewModel(
    this._service,
    this._result, {
    this._shareService = const ShareService(),
    this._storiesService = const InstagramStoriesService(),
    PhotoLibraryService? photoLibraryService,
  }) : _photoLibraryService = photoLibraryService ?? PhotoLibraryService();

  static const int _secondsPerMinute = 60;
  static const int _photoCardIndex = 1;
  static const String _fileNameFallback = 'floww-workout';
  static const String _savedMessage = 'Saved to your photos.';
  static const String _genericErrorMessage =
      'Something went wrong. Please try again.';
  static const String _siteLabel = 'flowwapp.com';
  static const String _handleLabel = '@flowwapp_';
  static const int _maxMuscleTags = 3;

  final WorkoutSessionService _service;
  final WorkoutCompletionResult _result;
  final ShareService _shareService;
  final InstagramStoriesService _storiesService;
  final PhotoLibraryService _photoLibraryService;

  int _sharePageIndex = 0;
  RecoveryMood? _selectedMood;
  Uint8List? _sharePhotoBytes;
  ShareTarget? _busyTarget;
  String? _statusMessage;

  int get sharePageIndex => _sharePageIndex;

  ShareTarget? get busyTarget => _busyTarget;

  bool get isSharing => _busyTarget != null;

  String? get statusMessage => _statusMessage;

  Uint8List? get sharePhotoBytes => _sharePhotoBytes;

  RecoveryMood? get selectedMood => _selectedMood;

  int? _selectedEffort;
  SessionRating? _selectedRating;

  static const int maxEffort = 10;

  int? get selectedEffort => _selectedEffort;

  SessionRating? get selectedRating => _selectedRating;

  bool get isRestoreSession =>
      _session.state == AppThemeMode.restore.name ||
      _session.exercises.any(
        (entry) => entry.id.startsWith(SessionDose.restorePrefix),
      );

  static const int minEffort = 1;

  String get effortTitle => 'How hard was it?';

  String get effortHint => 'Slide to rate';

  String effortLabelOf(int value) {
    if (value <= 2) return 'Very easy';
    if (value <= 4) return 'Easy';
    if (value <= 6) return 'Moderate';
    if (value <= 8) return 'Hard';
    if (value == 9) return 'Very hard';
    return 'Max effort';
  }

  String get ratingTitle => isRestoreSession
      ? 'Did you need today\'s recovery?'
      : 'How did today\'s dose feel?';

  List<SessionRating> get ratingOptions => isRestoreSession
      ? SessionRating.restoreOptions
      : SessionRating.trainingOptions;

  bool get asksEffort => !isRestoreSession;

  bool get canSaveRecovery =>
      _selectedMood != null ||
      _selectedEffort != null ||
      _selectedRating != null;

  void selectEffort(int value) {
    if (value == _selectedEffort) return;
    _selectedEffort = value;
    notifyListeners();
  }

  void selectRating(SessionRating rating) {
    if (rating == _selectedRating) return;
    _selectedRating = rating;
    notifyListeners();
  }

  WorkoutSessionEntity get _session => _result.session;

  String get sessionId => _session.id;

  WorkoutSessionService get sessionService => _service;

  int get _flowScoreGain => _result.flowScoreAfter - _result.flowScoreBefore;

  bool get _hasFlowScore => _result.hasFlowScore;

  String get _scoreMessage {
    if (!_hasFlowScore) {
      return 'Outstanding effort. Your FLOWW Score unlocks once WAVE has a '
          'little more data, like sleep or a check-in.';
    }
    if (_flowScoreGain > 0) {
      return 'Outstanding effort. Your FLOWW Score went up today.';
    }
    if (_flowScoreGain < 0) {
      return 'Outstanding effort. Hard training adds strain, so today\'s '
          'score dips a little and climbs back as you recover.';
    }
    return 'Outstanding effort. Your FLOWW Score is holding steady.';
  }

  String get _gainLabel {
    if (!_hasFlowScore) return 'Soon';
    if (_flowScoreGain > 0) return '+$_flowScoreGain pts';
    if (_flowScoreGain < 0) return '−${_flowScoreGain.abs()} pts';
    return 'Steady';
  }

  String get _gainCaption {
    if (!_hasFlowScore) return 'needs more data';
    if (_flowScoreGain < 0) return 'training strain';
    if (_flowScoreGain > 0) return 'today';
    return 'no change';
  }

  String _scoreLabel(int score) => _hasFlowScore ? '$score' : '–';

  List<String> get _muscleTags {
    final muscles = _session.muscleActivation;
    final count = muscles.length < _maxMuscleTags
        ? muscles.length
        : _maxMuscleTags;
    return [for (var i = 0; i < count; i++) muscles[i].name];
  }

  String get _modeLabel =>
      _session.focus.isEmpty ? 'FLOW MODE' : _session.focus.toUpperCase();

  String get _headline {
    final effect = _session.trainingEffect;
    if (effect >= 4.5) return 'Absolute machine!';
    if (effect >= 3.5) return 'Strong session!';
    if (effect >= 2.5) return 'Solid work today.';
    return 'Movement logged.';
  }

  String get _caption =>
      '${WorkoutMetrics.effectRatingOf(_session.trainingEffect)} training '
      'effect · ${_session.totalSets} sets';

  int get _durationMinutes => _session.durationSeconds ~/ _secondsPerMinute;

  String get _durationValue => '$_durationMinutes';

  String get _volumeValue => NumberFormatter.grouped(_session.volumeKg.round());

  WorkoutCompleteItem get summary => WorkoutCompleteItem(
    icon: AppIcons.perfectDay,
    title: 'Workout Complete!',
    message: _scoreMessage,
    scoreLabel: 'FLOWW Score',
    previousScoreLabel: _scoreLabel(_result.flowScoreBefore),
    newScoreLabel: _scoreLabel(_result.flowScoreAfter),
    gainLabel: _gainLabel,
    gainCaption: _gainCaption,
    stats: [
      WorkoutStatItem(
        icon: AppIcons.timer,
        title: 'Duration',
        value: '~ $_durationValue',
        unit: 'min',
      ),
      WorkoutStatItem(
        icon: AppIcons.streak,
        title: 'Calories',
        value: '~ ${NumberFormatter.grouped(_session.caloriesKcal)}',
        unit: 'kcal',
      ),
    ],
    shareLabel: 'Share',
    doneLabel: 'Back to Workouts',
  );

  WorkoutShareItem get share => WorkoutShareItem(
    promptLabel: 'Share & get reposted!',
    cards: [_heroCard, _statsCard],
    targets: const [
      ShareTargetItem(
        target: ShareTarget.stories,
        assetPath: AppImages.instagramIcon,
        label: 'Stories',
      ),
      ShareTargetItem(
        target: ShareTarget.strava,
        assetPath: AppImages.stravaIcon,
        label: 'Strava',
      ),
      ShareTargetItem(
        target: ShareTarget.addImage,
        icon: AppIcons.photo,
        label: 'Add an image',
      ),
      ShareTargetItem(
        target: ShareTarget.downloadImage,
        icon: AppIcons.download,
        label: 'Download image',
      ),
      ShareTargetItem(
        target: ShareTarget.share,
        icon: AppIcons.share,
        label: 'Share',
      ),
    ],
  );

  WorkoutShareCardItem get _heroCard => WorkoutShareCardItem(
    brandLabel: 'Floww',
    sessionLabel: _session.name,
    modeLabel: _modeLabel,
    caption: _caption,
    headline: _headline,
    stats: [_timeStat, _volumeStat],
    tags: _muscleTags,
    siteLabel: _siteLabel,
    handleLabel: _handleLabel,
    hasPhotoSlot: false,
    photoHint: '',
    photoHintSuffix: '',
  );

  WorkoutShareCardItem get _statsCard => WorkoutShareCardItem(
    brandLabel: 'Floww',
    sessionLabel: _session.name,
    modeLabel: null,
    caption: null,
    headline: null,
    stats: [
      _timeStat,
      ShareStatItem(
        label: 'Records',
        value: '${_session.personalRecords.length}',
        unit: '',
        icon: AppIcons.trophy,
      ),
      ShareStatItem(
        label: 'Calories',
        value: NumberFormatter.grouped(_session.caloriesKcal),
        unit: 'kcal',
      ),
      _volumeStat,
    ],
    tags: _muscleTags,
    siteLabel: _siteLabel,
    handleLabel: _handleLabel,
    hasPhotoSlot: true,
    photoHint: 'Add a photo and share\nyour progress',
    photoHintSuffix: ' (Optional)',
    photoBytes: _sharePhotoBytes,
  );

  ShareStatItem get _timeStat =>
      ShareStatItem(label: 'Time', value: _durationValue, unit: 'min');

  ShareStatItem get _volumeStat =>
      ShareStatItem(label: 'Total Weight', value: _volumeValue, unit: 'kg');

  RecoveryCheckInItem get recovery => const RecoveryCheckInItem(
    title: 'Recovery Check-In',
    subtitle: 'How do you feel after today\'s session?',
    moods: [
      RecoveryMoodItem(
        mood: RecoveryMood.great,
        icon: AppIcons.mood,
        label: 'Great',
      ),
      RecoveryMoodItem(
        mood: RecoveryMood.okay,
        icon: AppIcons.moodOkay,
        label: 'Okay',
      ),
      RecoveryMoodItem(
        mood: RecoveryMood.tired,
        icon: AppIcons.moodLow,
        label: 'Tired',
      ),
      RecoveryMoodItem(
        mood: RecoveryMood.sore,
        icon: AppIcons.recovery,
        label: 'Sore',
      ),
    ],
    skipLabel: 'Skip',
    saveLabel: 'Save',
  );

  String get _shareFileName {
    final slug = _session.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty ? _fileNameFallback : 'floww-$slug';
  }

  String get _shareText =>
      '${_session.name} · $_durationValue min · $_volumeValue kg '
      '$_siteLabel';

  void selectSharePage(int index) {
    if (index == _sharePageIndex) return;
    _sharePageIndex = index;
    _statusMessage = null;
    notifyListeners();
  }

  void clearStatusMessage() {
    if (_statusMessage == null) return;
    _statusMessage = null;
    notifyListeners();
  }

  Future<void> handleShareTarget(
    ShareTarget target,
    ShareCardCapture capture,
  ) async {
    if (_busyTarget != null) return;
    _busyTarget = target;
    _statusMessage = null;
    notifyListeners();
    try {
      switch (target) {
        case ShareTarget.addImage:
          await _pickSharePhoto();
        case ShareTarget.downloadImage:
          await _shareService.saveImageToGallery(
            await capture(),
            name: _shareFileName,
          );
          _statusMessage = _savedMessage;
        case ShareTarget.stories:
          await _shareToStories(await capture());
        case ShareTarget.strava:
        case ShareTarget.share:
          await _shareService.shareImage(
            await capture(),
            name: _shareFileName,
            text: _shareText,
          );
      }
    } on ShareException catch (error) {
      _statusMessage = error.message;
    } on FoodCameraException catch (error) {
      _statusMessage = error.message;
    } catch (error, stackTrace) {
      debugPrint('handleShareTarget failed: $error\n$stackTrace');
      _statusMessage = _genericErrorMessage;
    } finally {
      _busyTarget = null;
      notifyListeners();
    }
  }

  Future<void> _shareToStories(Uint8List bytes) async {
    if (await _storiesService.shareSticker(bytes)) return;
    await _shareService.shareImage(
      bytes,
      name: _shareFileName,
      text: _shareText,
    );
  }

  Future<void> _pickSharePhoto() async {
    final bytes = await _photoLibraryService.pickPhoto();
    if (bytes == null) return;
    _sharePhotoBytes = bytes;
    _sharePageIndex = _photoCardIndex;
  }

  void selectMood(RecoveryMood mood) {
    if (mood == _selectedMood) return;
    _selectedMood = mood;
    notifyListeners();
  }

  Future<void> saveRecovery() async {
    if (!canSaveRecovery) return;
    await _service.saveSessionFeedback(
      _session.id,
      mood: _selectedMood,
      rpe: _selectedEffort,
      rating: _selectedRating,
    );
  }
}
