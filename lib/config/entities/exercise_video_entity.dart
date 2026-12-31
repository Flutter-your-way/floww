enum ExerciseVideoKind {
  gym('gym'),
  yoga('yoga');

  const ExerciseVideoKind(this.value);

  final String value;
}

enum ExerciseVideoScreen {
  activeWorkout('active_workout'),
  exerciseLibrary('exercise_library'),
  yogaClass('yoga_class'),
  yogaLesson('yoga_lesson');

  const ExerciseVideoScreen(this.value);

  final String value;
}

enum ExerciseVideoLock {
  plan('plan'),
  limit('limit'),
  disabled('disabled');

  const ExerciseVideoLock(this.value);

  final String value;

  static ExerciseVideoLock? of(Object? value) {
    for (final lock in values) {
      if (lock.value == value) return lock;
    }
    return null;
  }
}

class ExerciseVideo {
  const ExerciseVideo({
    required this.videoUrl,
    required this.isPortrait,
    required this.expiresAt,
    this.thumbnailUrl,
    this.lock,
  });

  static ExerciseVideo? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final videoUrl = json['videoUrl'];
    final expiresAt = DateTime.tryParse(json['expiresAt'] as String? ?? '');
    if (videoUrl is! String || videoUrl.isEmpty || expiresAt == null) {
      return null;
    }
    return ExerciseVideo(
      videoUrl: videoUrl,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      isPortrait: json['isPortrait'] as bool? ?? true,
      expiresAt: expiresAt,
    );
  }

  static ExerciseVideo? fromResponse(Map<String, dynamic> data) {
    if (data['locked'] != true) return fromJson(data['video']);
    final lock = ExerciseVideoLock.of(data['reason']) ?? ExerciseVideoLock.plan;
    if (lock == ExerciseVideoLock.disabled) return null;
    final poster = data['video'];
    final json = poster is Map<String, dynamic>
        ? poster
        : const <String, dynamic>{};
    return ExerciseVideo(
      videoUrl: '',
      thumbnailUrl: json['thumbnailUrl'] as String?,
      isPortrait: json['isPortrait'] as bool? ?? true,
      expiresAt:
          DateTime.tryParse(json['expiresAt'] as String? ?? '') ??
          DateTime.now(),
      lock: lock,
    );
  }

  final String videoUrl;
  final String? thumbnailUrl;
  final bool isPortrait;
  final DateTime expiresAt;
  final ExerciseVideoLock? lock;

  bool get isLocked => lock != null;

  bool get isPlayable => !isLocked && videoUrl.isNotEmpty && !isExpired;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Map<String, dynamic> toJson() => {
    'videoUrl': videoUrl,
    'thumbnailUrl': thumbnailUrl,
    'isPortrait': isPortrait,
    'expiresAt': expiresAt.toIso8601String(),
  };
}
