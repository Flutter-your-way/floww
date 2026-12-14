import {DocumentData} from "firebase-admin/firestore";
import {clamp, listOf, numberOf, recordOf} from "../common/utils";
import {
  TARGETS_DOC,
  USER_COLLECTIONS,
  userCollection,
} from "../constants/collections";
import {
  ageOf,
  healthScreeningOf,
  maxDeficitShareOf,
  proteinPerKgCapOf,
} from "./health.screening.helper";
import {isHolding, nutritionAdaptOf} from "./nutrition.adapt.helper";

const MIN_CALORIES = 1200;
const CALORIE_FLOORS: Record<string, number> = {Male: 1500, Female: 1200};
const NEUTRAL_CALORIE_FLOOR = 1350;
const MAX_CALORIES = 5000;
const TRAINING_KCAL_PER_KG_MINUTE = 0.05;
const DAYS_PER_WEEK = 7;
const MIN_WATER_ML = 2000;
const MAX_WATER_ML = 4000;
const OBESE_BMI = 30;
const SKIP_MEALS = "I often skip meals or eat very little";
const MAINTENANCE_DAYS = 14;
const MS_PER_DAY = 24 * 60 * 60 * 1000;
const SMALL_SURPLUS_LEVELS = ["IA", "AD"];
const FAT_SHARE = 0.25;
const SUGAR_SHARE = 0.1;
const PROTEIN_KCAL = 4;
const CARBS_KCAL = 4;
const FAT_KCAL = 9;
const FIBER_PER_THOUSAND = 14;
const WATER_ML_PER_KG = 35;
const SODIUM_MG = 2300;
const ML_PER_LITER = 1000;
const HEALTHY_BMI_CEILING = 25;
const CM_PER_METER = 100;

export const CALORIE_FACTOR_RANGE = {min: 0.85, max: 1.15};
export const PROTEIN_PER_KG_RANGE = {min: 1.2, max: 2.2};

export interface NutritionTargets {
  calories: number;
  proteinG: number;
  carbsG: number;
  fatsG: number;
  fiberG: number;
  sugarG: number;
  sodiumMg: number;
  waterMl: number;
}

const DEFAULT_TARGETS: NutritionTargets = {
  calories: 2450,
  proteinG: 200,
  carbsG: 310,
  fatsG: 90,
  fiberG: 30,
  sugarG: 50,
  sodiumMg: SODIUM_MG,
  waterMl: 2500,
};

const SEX_OFFSETS: Record<string, number> = {Male: 5, Female: -161};
const NEUTRAL_OFFSET = -78;

const ACTIVITY: Record<string, number> = {
  "Sedentary": 1.2,
  "Lightly Active": 1.3,
  "Active": 1.4,
  "Very Active": 1.5,
};
const DEFAULT_ACTIVITY = 1.3;

const GOAL_FACTORS: Record<string, number> = {
  "Lose Fat": 0.8,
  "Recomposition": 0.9,
  "Gain Muscle": 1.1,
};
const SMALL_SURPLUS = 1.05;
const DEFICIT_GOALS = ["Lose Fat", "Recomposition"];
const DEFICIT_PROTEIN_PER_KG = 2.0;
const MAINTENANCE_PROTEIN_PER_KG = 1.6;

export const baselineProteinPerKgOf = (details: DocumentData): number => {
  const goal = recordOf(details.goalsActivity).primaryGoal;
  return typeof goal === "string" && DEFICIT_GOALS.includes(goal) ?
    DEFICIT_PROTEIN_PER_KG :
    MAINTENANCE_PROTEIN_PER_KG;
};

export const goalFactorOf = (details: DocumentData, now: Date): number => {
  if (inMaintenanceWindow(details, now)) return 1;
  const goal = recordOf(details.goalsActivity).primaryGoal;
  if (typeof goal !== "string") return 1;
  const level = recordOf(details.trainingSetup).provisionalLevel;
  if (goal === "Gain Muscle" &&
    typeof level === "string" && SMALL_SURPLUS_LEVELS.includes(level)) {
    return SMALL_SURPLUS;
  }
  return GOAL_FACTORS[goal] ?? 1;
};

export const inMaintenanceWindow = (
  details: DocumentData,
  now: Date,
): boolean => {
  if (recordOf(details.healthDiet).eatingNow !== SKIP_MEALS) return false;
  const since = Date.parse(
    String(details.completedAt ?? details.startedAt ?? ""));
  if (Number.isNaN(since)) return true;
  return now.getTime() - since < MAINTENANCE_DAYS * MS_PER_DAY;
};

const TRAINING_SECTIONS: Record<string, string> = {
  Gym: "gymDetails",
  Calisthenics: "calisthenicsDetails",
  Yoga: "yogaDetails",
};

const positive = (value: unknown): number | null => {
  const amount = numberOf(value, NaN);
  return Number.isFinite(amount) && amount > 0 ? amount : null;
};

const minutesOfLabel = (value: unknown): number | null => {
  if (typeof value !== "string") return null;
  const minutes = Number.parseInt(value, 10);
  return Number.isFinite(minutes) && minutes > 0 ? minutes : null;
};

export const plannedMinutesPerWeekOf = (details: DocumentData): number => {
  const setup = recordOf(details.trainingSetup);
  const setupDays = listOf(setup.trainingDays).length;
  const setupMinutes = positive(setup.sessionMinutes);
  if (setupDays > 0 && setupMinutes !== null) {
    return setupDays * setupMinutes;
  }
  const type = setup.trainingType;
  const key = typeof type === "string" ? TRAINING_SECTIONS[type] : undefined;
  if (!key) return 0;
  const section = recordOf(details[key]);
  const days = listOf(section.trainingDays ?? section.practiceDays).length;
  const minutes = minutesOfLabel(
    section.workoutDuration ?? section.practiceDuration);
  return days * (minutes ?? 0);
};

export const referenceWeightKgOf = (details: DocumentData): number | null => {
  const profile = recordOf(details.profile);
  const weightKg = positive(profile.weightKg);
  const heightCm = positive(profile.heightCm);
  if (weightKg === null) return null;
  if (heightCm === null) return weightKg;
  const heightM = heightCm / CM_PER_METER;
  if (weightKg / (heightM * heightM) < OBESE_BMI) return weightKg;
  const target = positive(recordOf(details.goalsActivity).targetWeightKg);
  if (target !== null && target < weightKg) return target;
  return HEALTHY_BMI_CEILING * heightM * heightM;
};

const CALISTHENICS_PROTEIN_PER_KG_RANGE = {min: 1.6, max: 2.2};

const proteinRangeOf = (details: DocumentData) =>
  recordOf(details.trainingSetup).trainingType === "Calisthenics" ?
    CALISTHENICS_PROTEIN_PER_KG_RANGE :
    PROTEIN_PER_KG_RANGE;

const adjustmentsOf = (details: DocumentData) => {
  const blueprint = recordOf(details.blueprint);
  const proteinPerKg = positive(blueprint.proteinPerKg);
  const range = proteinRangeOf(details);
  return {
    calorieFactor: clamp(
      numberOf(blueprint.calorieFactor, 1),
      CALORIE_FACTOR_RANGE.min,
      CALORIE_FACTOR_RANGE.max,
    ),
    proteinPerKg: clamp(
      proteinPerKg ?? baselineProteinPerKgOf(details),
      range.min,
      range.max,
    ),
  };
};

export const calorieFloorOf = (bmr: number, sex: string): number =>
  Math.max(
    Math.round(bmr),
    CALORIE_FLOORS[sex] ?? NEUTRAL_CALORIE_FLOOR,
    MIN_CALORIES,
  );

const waterOf = (liters: number | null, weightKg: number): number =>
  liters !== null ?
    Math.round(liters * ML_PER_LITER) :
    clamp(Math.round(weightKg * WATER_ML_PER_KG), MIN_WATER_ML, MAX_WATER_ML);

export const nutritionTargetsOf = (
  details: DocumentData,
  now: Date = new Date(),
): NutritionTargets => {
  const profile = recordOf(details.profile);
  const goals = recordOf(details.goalsActivity);
  const permissions = recordOf(details.targetsPermissions);
  const waterLiters = positive(permissions.waterTargetLiters);

  const weightKg = positive(profile.weightKg);
  const heightCm = positive(profile.heightCm);
  const age = ageOf(profile.dateOfBirth, now);

  if (weightKg === null || heightCm === null || age === null) {
    return waterLiters === null ?
      DEFAULT_TARGETS :
      {...DEFAULT_TARGETS, waterMl: Math.round(waterLiters * ML_PER_LITER)};
  }

  const sex = typeof profile.biologicalSex === "string" ?
    profile.biologicalSex :
    "";
  const bmr = 10 * weightKg + 6.25 * heightCm - 5 * age +
    (SEX_OFFSETS[sex] ?? NEUTRAL_OFFSET);

  const activityLevel = typeof goals.activityLevel === "string" ?
    goals.activityLevel :
    "";
  const trainingKcal = TRAINING_KCAL_PER_KG_MINUTE * weightKg *
    plannedMinutesPerWeekOf(details) / DAYS_PER_WEEK;
  const adjustments = adjustmentsOf(details);
  const screening = healthScreeningOf(details);
  const adapt = nutritionAdaptOf(details);
  const maintenance = adapt.maintenanceKcal ??
    bmr * (ACTIVITY[activityLevel] ?? DEFAULT_ACTIVITY) + trainingKcal;
  const goalFactor = isHolding(adapt, now.toISOString().slice(0, 10)) ?
    1 :
    goalFactorOf(details, now);
  const boost = goalFactor < 1 ? adapt.boost : 1;
  const calories = Math.min(
    Math.max(
      Math.round(
        maintenance * goalFactor * boost * adjustments.calorieFactor,
      ),
      Math.round(maintenance * (1 - maxDeficitShareOf(screening))),
      calorieFloorOf(bmr, sex),
    ),
    MAX_CALORIES,
  );

  const proteinPerKg = Math.min(
    adjustments.proteinPerKg,
    proteinPerKgCapOf(screening) ?? adjustments.proteinPerKg,
  );
  const proteinG = (referenceWeightKgOf(details) ?? weightKg) * proteinPerKg;
  const fatG = calories * FAT_SHARE / FAT_KCAL;
  const carbsG = Math.max(
    0,
    (calories - proteinG * PROTEIN_KCAL - fatG * FAT_KCAL) / CARBS_KCAL,
  );

  return {
    calories,
    proteinG: Math.round(proteinG),
    carbsG: Math.round(carbsG),
    fatsG: Math.round(fatG),
    fiberG: Math.round(calories / 1000 * FIBER_PER_THOUSAND),
    sugarG: Math.round(calories * SUGAR_SHARE / CARBS_KCAL),
    sodiumMg: SODIUM_MG,
    waterMl: waterOf(waterLiters, weightKg),
  };
};

export interface EnergyProfile {
  maintenance: number;
  floor: number;
  inDeficit: boolean;
}

export const energyProfileOf = (
  details: DocumentData,
  now: Date = new Date(),
): EnergyProfile | null => {
  const profile = recordOf(details.profile);
  const weightKg = positive(profile.weightKg);
  const heightCm = positive(profile.heightCm);
  const age = ageOf(profile.dateOfBirth, now);
  if (weightKg === null || heightCm === null || age === null) return null;
  const sex = typeof profile.biologicalSex === "string" ?
    profile.biologicalSex :
    "";
  const bmr = 10 * weightKg + 6.25 * heightCm - 5 * age +
    (SEX_OFFSETS[sex] ?? NEUTRAL_OFFSET);
  const goals = recordOf(details.goalsActivity);
  const activityLevel = typeof goals.activityLevel === "string" ?
    goals.activityLevel :
    "";
  const trainingKcal = TRAINING_KCAL_PER_KG_MINUTE * weightKg *
    plannedMinutesPerWeekOf(details) / DAYS_PER_WEEK;
  return {
    maintenance: Math.round(
      bmr * (ACTIVITY[activityLevel] ?? DEFAULT_ACTIVITY) + trainingKcal),
    floor: calorieFloorOf(bmr, sex),
    inDeficit: goalFactorOf(details, now) < 1,
  };
};

export const targetsDoc = (uid: string) =>
  userCollection(uid, USER_COLLECTIONS.targets).doc(TARGETS_DOC);

export const saveNutritionTargets = async (
  uid: string,
  details: DocumentData,
): Promise<NutritionTargets> => {
  const targets = nutritionTargetsOf(details);
  const ref = targetsDoc(uid);
  const stored = (await ref.get()).data();
  const unchanged = stored !== undefined &&
    (Object.keys(targets) as (keyof NutritionTargets)[])
      .every((key) => stored[key] === targets[key]);
  if (!unchanged) {
    await ref.set({...targets, updatedAt: new Date().toISOString()});
  }
  return targets;
};
