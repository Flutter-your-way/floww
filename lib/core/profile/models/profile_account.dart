import 'package:floww/config/entities/measurement_system.dart';
import 'package:floww/config/entities/subscription_entity.dart';
import 'package:floww/core/nutrition/models/nutrition_adapt.dart';
import 'package:floww/core/safety/models/health_screening.dart';

class ProfileAccount {
  const ProfileAccount({
    this.name,
    this.email,
    this.avatarUrl,
    this.heightCm,
    this.weightKg,
    this.dateOfBirth,
    this.biologicalSex,
    this.activityLevel,
    this.targetWeightKg,
    this.unitSystem = MeasurementSystem.metric,
    this.goal,
    this.diet,
    this.experience,
    this.trainingType,
    this.trainingDaysPerWeek,
    this.stepsTarget,
    this.sleepTargetHours,
    this.bedtimeMinutes,
    this.waterTargetLiters,
    this.flowBaseline,
    this.memberSince,
    this.subscription,
    this.healthScreening = HealthScreening.empty,
    this.sessionMinutes,
    this.provisionalLevel,
    this.eatingNow,
    this.onboardedAt,
    this.calorieFactor,
    this.proteinPerKg,
    this.nutritionAdapt = NutritionAdapt.none,
  });

  final int? sessionMinutes;
  final String? provisionalLevel;
  final String? eatingNow;
  final DateTime? onboardedAt;
  final double? calorieFactor;
  final double? proteinPerKg;
  final NutritionAdapt nutritionAdapt;

  static const empty = ProfileAccount();

  final String? name;
  final String? email;
  final String? avatarUrl;
  final double? heightCm;
  final double? weightKg;
  final DateTime? dateOfBirth;
  final String? biologicalSex;
  final String? activityLevel;
  final double? targetWeightKg;
  final MeasurementSystem unitSystem;
  final String? goal;
  final String? diet;
  final String? experience;
  final String? trainingType;
  final int? trainingDaysPerWeek;
  final double? stepsTarget;
  final double? sleepTargetHours;
  final int? bedtimeMinutes;
  final double? waterTargetLiters;
  final int? flowBaseline;
  final DateTime? memberSince;
  final SubscriptionEntity? subscription;
  final HealthScreening healthScreening;

  bool get isPremium => subscription?.hasAccess(DateTime.now()) ?? false;

  int? get ageYears {
    final birth = dateOfBirth;
    if (birth == null) return null;
    final now = DateTime.now();
    var age = now.year - birth.year;
    final hadBirthday =
        now.month > birth.month ||
        (now.month == birth.month && now.day >= birth.day);
    if (!hadBirthday) age -= 1;
    return age > 0 && age < 120 ? age : null;
  }

  ProfileAccount copyWith({SubscriptionEntity? subscription}) => ProfileAccount(
    name: name,
    email: email,
    avatarUrl: avatarUrl,
    heightCm: heightCm,
    weightKg: weightKg,
    dateOfBirth: dateOfBirth,
    biologicalSex: biologicalSex,
    activityLevel: activityLevel,
    targetWeightKg: targetWeightKg,
    unitSystem: unitSystem,
    goal: goal,
    diet: diet,
    experience: experience,
    trainingType: trainingType,
    trainingDaysPerWeek: trainingDaysPerWeek,
    stepsTarget: stepsTarget,
    sleepTargetHours: sleepTargetHours,
    bedtimeMinutes: bedtimeMinutes,
    waterTargetLiters: waterTargetLiters,
    flowBaseline: flowBaseline,
    memberSince: memberSince,
    subscription: subscription ?? this.subscription,
    healthScreening: healthScreening,
    sessionMinutes: sessionMinutes,
    provisionalLevel: provisionalLevel,
    eatingNow: eatingNow,
    onboardedAt: onboardedAt,
    calorieFactor: calorieFactor,
    proteinPerKg: proteinPerKg,
    nutritionAdapt: nutritionAdapt,
  );
}
