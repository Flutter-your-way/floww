import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';

class LoggedSetEntry {
  const LoggedSetEntry({
    required this.reps,
    required this.loggedAt,
    this.weightKg,
    this.repsInReserve,
    this.type = SetType.working,
    this.durationSeconds,
    this.form,
    this.painScore,
    this.restUsedSeconds,
  });

  factory LoggedSetEntry.fromJson(Map<String, dynamic> json) => LoggedSetEntry(
    reps: (json['reps'] as num? ?? 0).toInt(),
    loggedAt: DateTime.parse(json['loggedAt'] as String).toLocal(),
    weightKg: (json['weightKg'] as num?)?.toDouble(),
    repsInReserve: (json['repsInReserve'] as num?)?.toInt(),
    type: SetType.fromId(json['type'] as String?),
    durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
    form: SetForm.fromId(json['form'] as String?),
    painScore: (json['painScore'] as num?)?.toInt(),
    restUsedSeconds: (json['restUsed'] as num?)?.toInt(),
  );

  static const int secondsPerEffortRep = 3;

  final int reps;
  final DateTime loggedAt;
  final double? weightKg;
  final int? repsInReserve;
  final SetType type;
  final int? durationSeconds;
  final SetForm? form;
  final int? painScore;
  final int? restUsedSeconds;

  bool get isWorking => type.countsTowardVolume;

  double get volumeKg => isWorking ? (weightKg ?? 0) * reps : 0;

  double get effortReps => reps + (durationSeconds ?? 0) / secondsPerEffortRep;

  int get workSeconds => durationSeconds ?? reps * secondsPerEffortRep;

  double? get estimatedOneRepMaxKg {
    final weight = weightKg;
    if (!isWorking || weight == null || weight <= 0 || reps <= 0) return null;
    return WorkoutEntryEntity.estimatedOneRepMax(weight, reps);
  }

  LoggedSetEntry copyWith({
    int? reps,
    double? weightKg,
    int? repsInReserve,
    SetType? type,
    int? durationSeconds,
    SetForm? form,
    int? painScore,
    int? restUsedSeconds,
  }) => LoggedSetEntry(
    reps: reps ?? this.reps,
    loggedAt: loggedAt,
    weightKg: weightKg ?? this.weightKg,
    repsInReserve: repsInReserve ?? this.repsInReserve,
    type: type ?? this.type,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    form: form ?? this.form,
    painScore: painScore ?? this.painScore,
    restUsedSeconds: restUsedSeconds ?? this.restUsedSeconds,
  );

  Map<String, dynamic> toJson() => {
    'reps': reps,
    'loggedAt': AppDateUtils.isoKey(loggedAt),
    if (weightKg != null) 'weightKg': weightKg,
    if (repsInReserve != null) 'repsInReserve': repsInReserve,
    'type': type.id,
    if (durationSeconds != null) 'durationSeconds': durationSeconds,
    if (form != null) 'form': form!.id,
    if (painScore != null) 'painScore': painScore,
    if (restUsedSeconds != null) 'restUsed': restUsedSeconds,
  };
}

class WorkoutEntryEntity {
  const WorkoutEntryEntity({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.section,
    required this.targetSets,
    required this.targetReps,
    required this.restSeconds,
    required this.repsInReserve,
    required this.met,
    required this.muscleShares,
    this.targetWeightKg,
    this.imageUrl,
    this.mistakes = const [],
    this.guidelines = const [],
    this.equipmentItems = const [],
    this.sets = const [],
    this.isSkipped = false,
    this.trackingMode = TrackingMode.reps,
    this.groupId,
  });

  factory WorkoutEntryEntity.fromCatalog(
    ExerciseCatalogEntry exercise, {
    required String id,
    required WorkoutSectionKind section,
    int? sets,
    int? reps,
    int? restSeconds,
    int? repsInReserve,
    double? weightKg,
  }) => WorkoutEntryEntity(
    id: id,
    exerciseId: exercise.id,
    name: exercise.name,
    section: section,
    targetSets: sets ?? exercise.defaultSets,
    targetReps: reps ?? exercise.defaultReps,
    restSeconds: restSeconds ?? exercise.defaultRestSeconds,
    repsInReserve: repsInReserve ?? exercise.defaultRepsInReserve,
    met: exercise.met,
    muscleShares: exercise.muscleShares,
    targetWeightKg:
        weightKg ??
        (exercise.isBodyweight ? null : exercise.defaultWeightKg),
    imageUrl: exercise.imageUrl,
    mistakes: exercise.mistakes,
    guidelines: exercise.guidelines,
    equipmentItems: exercise.equipmentItems,
    trackingMode: exercise.trackingMode,
  );

  factory WorkoutEntryEntity.fromJson(Map<String, dynamic> json) =>
      WorkoutEntryEntity(
        id: json['id'] as String,
        exerciseId: json['exerciseId'] as String? ?? json['id'] as String,
        name: json['name'] as String,
        section: WorkoutSectionKind.fromId(json['section'] as String?),
        targetSets: (json['targetSets'] as num? ?? 0).toInt(),
        targetReps: (json['targetReps'] as num? ?? 0).toInt(),
        restSeconds: (json['restSeconds'] as num? ?? 0).toInt(),
        repsInReserve: (json['repsInReserve'] as num? ?? 0).toInt(),
        met: (json['met'] as num? ?? 5).toDouble(),
        muscleShares: ExerciseCatalogEntry.sharesOf(json['muscleShares']),
        targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble(),
        imageUrl: json['imageUrl'] as String?,
        mistakes: ExerciseCatalogEntry.cuesOf(json['mistakes']),
        guidelines: ExerciseCatalogEntry.cuesOf(json['guidelines']),
        equipmentItems: ExerciseCatalogEntry.cuesOf(json['equipmentItems']),
        sets: _setsOf(json['sets']),
        isSkipped: json['isSkipped'] as bool? ?? false,
        trackingMode: TrackingMode.fromId(json['trackingMode'] as String?),
        groupId: json['groupId'] as String?,
      );

  static const int _epleyDivisor = 30;

  final String id;
  final String exerciseId;
  final String name;
  final WorkoutSectionKind section;
  final int targetSets;
  final int targetReps;
  final int restSeconds;
  final int repsInReserve;
  final double met;
  final Map<String, double> muscleShares;
  final double? targetWeightKg;
  final String? imageUrl;
  final List<ExerciseCueEntry> mistakes;
  final List<ExerciseCueEntry> guidelines;
  final List<ExerciseCueEntry> equipmentItems;
  final List<LoggedSetEntry> sets;
  final bool isSkipped;
  final TrackingMode trackingMode;
  final String? groupId;

  static double estimatedOneRepMax(double weightKg, int reps) =>
      reps == 1 ? weightKg : weightKg * (1 + reps / _epleyDivisor);

  bool get isBodyweight => targetWeightKg == null;

  bool get isTimed => trackingMode == TrackingMode.duration;

  bool get isSuperset => groupId != null;

  List<LoggedSetEntry> get workingSets => [
    for (final set in sets)
      if (set.isWorking) set,
  ];

  int get workingSetCount => workingSets.length;

  bool get isComplete => workingSetCount >= targetSets;

  bool get isDone => isSkipped || isComplete;

  double get creditedSets {
    if (targetSets <= 0) return 0;
    var credit = 0.0;
    for (final set in workingSets) {
      credit += _creditOf(set);
    }
    return credit > targetSets ? targetSets.toDouble() : credit;
  }

  double _creditOf(LoggedSetEntry set) {
    final seconds = set.durationSeconds;
    if (!isTimed || targetReps <= 0 || seconds == null) return 1;
    return (seconds / targetReps).clamp(0.0, 1.0);
  }

  int get completedReps {
    var total = 0;
    for (final set in workingSets) {
      total += set.reps;
    }
    return total;
  }

  int get completedSeconds {
    var total = 0;
    for (final set in workingSets) {
      total += set.durationSeconds ?? 0;
    }
    return total;
  }

  double get completedEffortReps {
    var total = 0.0;
    for (final set in workingSets) {
      total += set.effortReps;
    }
    return total;
  }

  double get completedVolumeKg {
    var total = 0.0;
    for (final set in sets) {
      total += set.volumeKg;
    }
    return total;
  }

  double get targetVolumeKg => (targetWeightKg ?? 0) * targetSets * targetReps;

  double? get bestSetWeightKg {
    double? best;
    for (final set in workingSets) {
      final weight = set.weightKg;
      if (weight == null) continue;
      if (best == null || weight > best) best = weight;
    }
    return best;
  }

  int get bestSetReps {
    var best = 0;
    for (final set in workingSets) {
      if (set.reps > best) best = set.reps;
    }
    return best;
  }

  int get bestSetSeconds {
    var best = 0;
    for (final set in workingSets) {
      final seconds = set.durationSeconds ?? 0;
      if (seconds > best) best = seconds;
    }
    return best;
  }

  double? get bestEstimatedOneRepMaxKg {
    double? best;
    for (final set in workingSets) {
      final value = set.estimatedOneRepMaxKg;
      if (value == null) continue;
      if (best == null || value > best) best = value;
    }
    return best;
  }

  LoggedSetEntry plannedSet(DateTime now) => LoggedSetEntry(
    reps: isTimed ? 0 : targetReps,
    loggedAt: now,
    weightKg: targetWeightKg,
    repsInReserve: repsInReserve,
    durationSeconds: isTimed ? targetReps : null,
  );

  WorkoutEntryEntity withPlannedSetsLogged(DateTime now) {
    if (isDone) return this;
    return copyWith(
      sets: [
        ...sets,
        for (var i = workingSetCount; i < targetSets; i++) plannedSet(now),
      ],
    );
  }

  WorkoutEntryEntity copyWith({
    String? id,
    String? exerciseId,
    String? name,
    List<LoggedSetEntry>? sets,
    bool? isSkipped,
    int? targetSets,
    int? targetReps,
    int? restSeconds,
    int? repsInReserve,
    double? targetWeightKg,
    String? imageUrl,
    double? met,
    Map<String, double>? muscleShares,
    List<ExerciseCueEntry>? mistakes,
    List<ExerciseCueEntry>? guidelines,
    List<ExerciseCueEntry>? equipmentItems,
    TrackingMode? trackingMode,
    String? groupId,
    bool clearGroup = false,
    bool clearWeight = false,
  }) => WorkoutEntryEntity(
    id: id ?? this.id,
    exerciseId: exerciseId ?? this.exerciseId,
    name: name ?? this.name,
    section: section,
    targetSets: targetSets ?? this.targetSets,
    targetReps: targetReps ?? this.targetReps,
    restSeconds: restSeconds ?? this.restSeconds,
    repsInReserve: repsInReserve ?? this.repsInReserve,
    met: met ?? this.met,
    muscleShares: muscleShares ?? this.muscleShares,
    targetWeightKg: clearWeight ? null : targetWeightKg ?? this.targetWeightKg,
    imageUrl: imageUrl ?? this.imageUrl,
    mistakes: mistakes ?? this.mistakes,
    guidelines: guidelines ?? this.guidelines,
    equipmentItems: equipmentItems ?? this.equipmentItems,
    sets: sets ?? this.sets,
    isSkipped: isSkipped ?? this.isSkipped,
    trackingMode: trackingMode ?? this.trackingMode,
    groupId: clearGroup ? null : groupId ?? this.groupId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'exerciseId': exerciseId,
    'name': name,
    'section': section.id,
    'targetSets': targetSets,
    'targetReps': targetReps,
    'restSeconds': restSeconds,
    'repsInReserve': repsInReserve,
    'met': met,
    'muscleShares': muscleShares,
    if (targetWeightKg != null) 'targetWeightKg': targetWeightKg,
    if (imageUrl != null) 'imageUrl': imageUrl,
    'mistakes': [for (final cue in mistakes) cue.toJson()],
    'guidelines': [for (final cue in guidelines) cue.toJson()],
    'equipmentItems': [for (final cue in equipmentItems) cue.toJson()],
    'sets': [for (final set in sets) set.toJson()],
    'isSkipped': isSkipped,
    'trackingMode': trackingMode.id,
    if (groupId != null) 'groupId': groupId,
  };

  static List<LoggedSetEntry> _setsOf(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map<String, dynamic>) LoggedSetEntry.fromJson(item),
    ];
  }
}

class WorkoutPlanEntity {
  const WorkoutPlanEntity({
    required this.id,
    required this.date,
    required this.name,
    required this.focus,
    required this.goal,
    required this.insight,
    required this.durationMinutes,
    required this.exercises,
    this.programId,
    this.programLabel = '',
    this.sessionId,
    this.isAdapted = false,
    this.isDeload = false,
    this.rescheduledTo,
    this.carriedFrom,
    this.contentMark,
  });

  factory WorkoutPlanEntity.fromJson(Map<String, dynamic> json) =>
      WorkoutPlanEntity(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        name: json['name'] as String,
        focus: json['focus'] as String? ?? '',
        goal: json['goal'] as String? ?? '',
        insight: json['insight'] as String? ?? '',
        durationMinutes: (json['durationMinutes'] as num? ?? 0).toInt(),
        exercises: entriesOf(json['exercises']),
        programId: json['programId'] as String?,
        programLabel: json['programLabel'] as String? ?? '',
        sessionId: json['sessionId'] as String?,
        isAdapted: json['isAdapted'] as bool? ?? false,
        isDeload: json['isDeload'] as bool? ?? false,
        rescheduledTo: json['rescheduledTo'] is String
            ? DateTime.tryParse(json['rescheduledTo'] as String)
            : null,
        carriedFrom: json[carriedFromField] is String
            ? DateTime.tryParse(json[carriedFromField] as String)
            : null,
        contentMark: json[contentMarkField] as String?,
      );

  static const String contentMarkField = 'contentMark';
  static const String rescheduledToField = 'rescheduledTo';
  static const String carriedFromField = 'carriedFrom';

  final String id;
  final DateTime date;
  final String name;
  final String focus;
  final String goal;
  final String insight;
  final int durationMinutes;
  final List<WorkoutEntryEntity> exercises;
  final String? programId;
  final String programLabel;
  final String? sessionId;
  final bool isAdapted;
  final bool isDeload;
  final DateTime? rescheduledTo;
  final DateTime? carriedFrom;
  final String? contentMark;

  static const int _markSeed = 0x811c9dc5;
  static const int _markPrime = 0x01000193;
  static const int _markMask = 0xffffffff;

  String get _currentMark {
    final text = [
      AppDateUtils.dateKey(date),
      for (final entry in exercises)
        [
          entry.id,
          entry.exerciseId,
          entry.targetSets,
          entry.targetReps,
          entry.restSeconds,
          entry.targetWeightKg?.toStringAsFixed(2),
        ].join(','),
    ].join('|');
    var hash = _markSeed;
    for (final unit in text.codeUnits) {
      hash = ((hash ^ unit) * _markPrime) & _markMask;
    }
    return hash.toRadixString(16);
  }

  bool get isAsBuilt => contentMark != null && contentMark == _currentMark;

  bool hasSameWork(WorkoutPlanEntity other) =>
      _currentMark == other._currentMark;

  WorkoutPlanEntity marked() => copyWith(contentMark: _currentMark);

  bool get isCarriedKey => carriedFrom != null;

  bool isScheduledFor(DateTime day) {
    final target = rescheduledTo;
    return target != null && AppDateUtils.isSameDay(target, day);
  }

  int get totalSets {
    var count = 0;
    for (final exercise in exercises) {
      count += exercise.targetSets;
    }
    return count;
  }

  WorkoutPlanEntity copyWithExercises(List<WorkoutEntryEntity> exercises) =>
      copyWith(exercises: exercises);

  WorkoutPlanEntity copyWith({
    DateTime? date,
    String? insight,
    List<WorkoutEntryEntity>? exercises,
    bool? isAdapted,
    DateTime? rescheduledTo,
    bool clearRescheduled = false,
    int? durationMinutes,
    String? name,
    DateTime? carriedFrom,
    String? contentMark,
  }) => WorkoutPlanEntity(
    id: id,
    date: date ?? this.date,
    name: name ?? this.name,
    focus: focus,
    goal: goal,
    insight: insight ?? this.insight,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    exercises: exercises ?? this.exercises,
    programId: programId,
    programLabel: programLabel,
    sessionId: sessionId,
    isAdapted: isAdapted ?? this.isAdapted,
    isDeload: isDeload,
    rescheduledTo: clearRescheduled
        ? null
        : rescheduledTo ?? this.rescheduledTo,
    carriedFrom: carriedFrom ?? this.carriedFrom,
    contentMark: contentMark ?? this.contentMark,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': AppDateUtils.dateKey(date),
    'name': name,
    'focus': focus,
    'goal': goal,
    'insight': insight,
    'durationMinutes': durationMinutes,
    'exercises': [for (final exercise in exercises) exercise.toJson()],
    if (programId != null) 'programId': programId,
    'programLabel': programLabel,
    if (sessionId != null) 'sessionId': sessionId,
    'isAdapted': isAdapted,
    'isDeload': isDeload,
    if (rescheduledTo != null)
      rescheduledToField: AppDateUtils.dateKey(rescheduledTo!),
    if (carriedFrom != null)
      carriedFromField: AppDateUtils.dateKey(carriedFrom!),
    if (contentMark != null) contentMarkField: contentMark,
  };

  static double creditedSetsOf(List<WorkoutEntryEntity> entries) {
    var credit = 0.0;
    for (final entry in entries) {
      credit += entry.creditedSets;
    }
    return credit;
  }

  static List<WorkoutEntryEntity> entriesOf(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map<String, dynamic>) WorkoutEntryEntity.fromJson(item),
    ];
  }
}
