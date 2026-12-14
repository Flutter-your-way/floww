import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/calisthenics/services/calisthenics_session_builder.dart';
import 'package:floww/core/gym/models/gym_plan.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/gym/services/gym_plan_mapper.dart';
import 'package:floww/core/gym/services/gym_session_builder.dart';
import 'package:floww/core/onboarding/data/onboarding_data.dart';

class SecondarySessionBuilder {
  const SecondarySessionBuilder._();

  static const String idPrefix = 'secondary-';
  static const int minutes = 25;
  static const int techniqueSets = 2;
  static const int maxMoves = 4;
  static const int prepItems = 2;
  static const int flowItems = 6;
  static const String calisthenicsSource = 'BG-01';
  static const String gymSource = 'GBG-01';

  static const Set<CalBlock> _calTechnique = {
    CalBlock.skill,
    CalBlock.strength,
    CalBlock.core,
  };
  static const Set<GymBlock> _gymTechnique = {
    GymBlock.strength,
    GymBlock.accessory,
    GymBlock.core,
  };

  static String? typeOf(Map<String, dynamic> answers) {
    final value = answers[OnboardingData.secondaryTypeId];
    if (value is! String) return null;
    return switch (value) {
      OnboardingData.gymType ||
      OnboardingData.calisthenicsType ||
      OnboardingData.yogaType => value,
      _ => null,
    };
  }

  static int? weekdayOf({
    required List<int> training,
    required Set<int> keyWeekdays,
  }) {
    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      if (!training.contains(weekday)) return weekday;
    }
    for (final weekday in training) {
      if (!keyWeekdays.contains(weekday)) return weekday;
    }
    return null;
  }

  static WorkoutPlanEntity? planOf({
    required String type,
    required String primary,
    required DateTime date,
    required Map<String, ExerciseCatalogEntry> catalog,
  }) {
    final entries = switch (type) {
      OnboardingData.calisthenicsType => _calisthenicsEntries(catalog),
      OnboardingData.gymType => _gymEntries(catalog),
      OnboardingData.yogaType => _flowEntries(primary, catalog),
      _ => const <WorkoutEntryEntity>[],
    };
    if (entries.isEmpty) return null;
    final isFlow = type == OnboardingData.yogaType;
    return WorkoutPlanEntity(
      id: '$idPrefix${AppDateUtils.dateKey(date)}',
      date: AppDateUtils.dateOnly(date),
      name: isFlow ? 'Mobility flow' : '$type technique',
      focus: isFlow ? 'Mobility' : 'Technique',
      goal: 'Secondary type',
      insight: isFlow
          ? 'Your weekly 20–30 min mobility flow. It counts toward strain and '
                'Balance, and never changes your main program.'
          : 'Your weekly 20–30 min $type technique session: easy sets, '
                'clean reps, no tendon-heavy moves. It counts toward strain '
                'and Balance, and never changes your main program.',
      durationMinutes: minutes,
      exercises: [
        for (final entry in entries) entry.copyWith(id: '$idPrefix${entry.id}'),
      ],
    );
  }

  static List<WorkoutEntryEntity> _calisthenicsEntries(
    Map<String, ExerciseCatalogEntry> catalog,
  ) {
    final session = _calSession();
    if (session == null) return const [];
    return [
      for (final item in _calPrep(session.items))
        ?CalisthenicsPlanMapper.entryOf(item, catalog),
      for (final item
          in session.items
              .where(
                (item) =>
                    item.kind == CalItemKind.main &&
                    item.tags.isEmpty &&
                    _calTechnique.contains(item.block),
              )
              .take(maxMoves))
        ?CalisthenicsPlanMapper.entryOf(
          item,
          catalog,
        )?.copyWith(targetSets: techniqueSets),
    ];
  }

  static CalPlannedSession? _calSession() {
    final program = CalisthenicsLibrary.program(calisthenicsSource);
    if (program == null) return null;
    final days = CalisthenicsLibrary.trainingDaysOf(program.id);
    if (days.isEmpty) return null;
    return CalisthenicsSessionBuilder.build(
      program: program,
      day: days.first,
      week: 1,
      profile: CalisthenicsProfile.standard,
    );
  }

  static Iterable<CalPlannedItem> _calPrep(List<CalPlannedItem> items) =>
      items.where((item) => item.kind == CalItemKind.warmUp).take(prepItems);

  static GymPlannedSession? _gymSession() {
    final program = GymLibrary.program(gymSource);
    if (program == null || program.trainingDays.isEmpty) return null;
    return GymSessionBuilder.build(
      program: program,
      day: program.trainingDays.first,
      week: 1,
      profile: GymProfile.standard,
    );
  }

  static List<WorkoutEntryEntity> _gymEntries(
    Map<String, ExerciseCatalogEntry> catalog,
  ) {
    final session = _gymSession();
    if (session == null) return const [];
    return [
      for (final item
          in session.items
              .where((item) => item.kind == GymItemKind.warmUp)
              .take(prepItems))
        ?GymPlanMapper.entryOf(item, catalog),
      for (final item
          in session.items
              .where(
                (item) =>
                    item.kind == GymItemKind.main &&
                    item.tags.isEmpty &&
                    !item.isMainLift &&
                    _gymTechnique.contains(item.block),
              )
              .take(maxMoves))
        ?GymPlanMapper.entryOf(
          item,
          catalog,
        )?.copyWith(targetSets: techniqueSets),
    ];
  }

  static List<WorkoutEntryEntity> _flowEntries(
    String primary,
    Map<String, ExerciseCatalogEntry> catalog,
  ) {
    if (primary == OnboardingData.gymType) {
      final session = _gymSession();
      if (session == null) return const [];
      return [
        for (final item
            in session.items
                .where(
                  (item) =>
                      item.block == GymBlock.mobility ||
                      item.kind == GymItemKind.coolDown,
                )
                .take(flowItems))
          ?GymPlanMapper.entryOf(item, catalog),
      ];
    }
    final session = _calSession();
    if (session == null) return const [];
    return [
      for (final item
          in session.items
              .where(
                (item) =>
                    item.block == CalBlock.mobility ||
                    item.kind == CalItemKind.coolDown,
              )
              .take(flowItems))
        ?CalisthenicsPlanMapper.entryOf(item, catalog),
    ];
  }
}
