import {DocumentData} from "firebase-admin/firestore";
import {clamp, hashKey, listOf, numberOf, recordOf} from "../common/utils";
import {
  healthScreeningOf,
  proteinPerKgCapOf,
} from "./health.screening.helper";
import {
  CALORIE_FACTOR_RANGE,
  NutritionTargets,
  PROTEIN_PER_KG_RANGE,
  baselineProteinPerKgOf,
  referenceWeightKgOf,
} from "./nutrition.goal.helper";
import {StartingPoint, startingPointOf} from "./onboarding.start.helper";

export interface OnboardingBlueprint {
  flowScore: number;
  flowScoreReason: string;
  workoutSplit: string;
  sleepHours: number;
  calorieFactor: number;
  proteinPerKg: number;
  waterMl: number;
  stepsTarget: number;
  startingPoint: StartingPoint;
}

interface Range {
  min: number;
  max: number;
}

export interface BlueprintRanges {
  calories: Range;
  proteinG: Range;
  waterMl: Range;
  sleepHours: Range;
  stepsTarget: Range;
}

export interface TargetEdits {
  calories?: number;
  proteinG?: number;
  waterMl?: number;
  sleepHours?: number;
  stepsTarget?: number;
}

const TRAINING_SECTIONS: Record<string, string> = {
  Gym: "gymDetails",
  Calisthenics: "calisthenicsDetails",
  Yoga: "yogaDetails",
};

const RECOMMENDED_SPLIT = "Recommended";
const DEFAULT_SPLIT = "Full Body";
const DEFAULT_SLEEP_HOURS = 8;
const SLEEP_RANGE = {min: 7, max: 9};
const SLEEP_STEP = 0.5;
const WATER_RANGE = {min: 2000, max: 4000};
const WATER_STEP_ML = 100;
const STEPS_RANGE = {min: 5000, max: 12000};
const STEPS_STEP = 500;
const DEFAULT_STEPS = 7000;
const ML_PER_LITER = 1000;
const WATER_ML_PER_KG = 35;
const PERCENT = 100;
const HASH_OMITTED_KEYS = [
  "uid",
  "startedAt",
  "completedAt",
  "updatedAt",
  "blueprint",
  "answerMeta",
  "pushbacks",
  "consent",
  "targetEdits",
];

const PILLAR_LABELS = {
  body: "Body",
  fuel: "Fuel",
  balance: "Balance",
} as const;

const textOf = (value: unknown): string =>
  typeof value === "string" ? value.trim() : "";

const roundTo = (value: number, step: number): number =>
  Math.round(value / step) * step;

const within = (value: number, range: Range): number =>
  clamp(Number.isFinite(value) ? value : range.min, range.min, range.max);

const trainingSectionOf = (details: DocumentData): Record<string, unknown> => {
  const type = textOf(recordOf(details.trainingSetup).trainingType);
  return recordOf(details[TRAINING_SECTIONS[type] ?? ""]);
};

const splitForDays = (days: number): string => {
  if (days >= 5) return "Push Pull Legs";
  if (days === 4) return "Upper Lower";
  return DEFAULT_SPLIT;
};

const workoutSplitOf = (details: DocumentData): string => {
  const setup = recordOf(details.trainingSetup);
  const type = textOf(setup.trainingType);
  const section = trainingSectionOf(details);
  const days = listOf(setup.trainingDays).length ||
    listOf(section.trainingDays ?? section.practiceDays).length;
  if (setup.coachLed === true) return "Your own program";
  if (type === "Yoga") {
    const style = textOf(section.preferredSplit ?? section.preferredStyle);
    return style ? `${style} Flow` : "Yoga Flow";
  }
  if (type === "Calisthenics") {
    return days >= 4 ? "Upper Lower" : DEFAULT_SPLIT;
  }
  const preferred = textOf(section.preferredSplit);
  return preferred && preferred !== RECOMMENDED_SPLIT ?
    preferred :
    splitForDays(days);
};

const reasonOf = (start: StartingPoint): string => {
  const pillars = (Object.keys(PILLAR_LABELS) as (keyof typeof PILLAR_LABELS)[])
    .filter((key) => start[key] !== null)
    .sort((a, b) => (start[a] ?? 0) - (start[b] ?? 0));
  const dose = Math.round(start.week1Dose * PERCENT);
  if (start.foundationBlock) {
    return "We start with a 2-week foundation block at 60%, sleep and " +
      "water first.";
  }
  if (pillars.length === 0) return `Week 1 runs at ${dose}%.`;
  return `${PILLAR_LABELS[pillars[0]]} is your lowest pillar, so week 1 ` +
    `runs at ${dose}%.`;
};

const proposedOf = (details: DocumentData, key: string): number | null => {
  const permissions = recordOf(details.targetsPermissions);
  const value = numberOf(recordOf(permissions.proposed)[key], NaN);
  return Number.isFinite(value) && value > 0 ? value : null;
};

const sleepHoursOf = (details: DocumentData): number =>
  within(
    roundTo(proposedOf(details, "sleepTargetHours") ?? DEFAULT_SLEEP_HOURS,
      SLEEP_STEP),
    SLEEP_RANGE,
  );

const waterMlOf = (details: DocumentData): number => {
  const liters = proposedOf(details, "waterTargetLiters");
  if (liters !== null) {
    return within(Math.round(liters * ML_PER_LITER), WATER_RANGE);
  }
  const weightKg = referenceWeightKgOf(details);
  return weightKg === null ?
    WATER_RANGE.min :
    within(roundTo(weightKg * WATER_ML_PER_KG, WATER_STEP_ML), WATER_RANGE);
};

const stepsOf = (details: DocumentData): number =>
  within(
    roundTo(proposedOf(details, "stepsTarget") ?? DEFAULT_STEPS, STEPS_STEP),
    STEPS_RANGE,
  );

export const baselineBlueprintOf = (
  details: DocumentData,
  historyBody: number | null = null,
): OnboardingBlueprint => {
  const startingPoint = startingPointOf(details, historyBody);
  return {
    flowScore: startingPoint.score,
    flowScoreReason: reasonOf(startingPoint),
    workoutSplit: workoutSplitOf(details),
    sleepHours: sleepHoursOf(details),
    calorieFactor: 1,
    proteinPerKg: baselineProteinPerKgOf(details),
    waterMl: waterMlOf(details),
    stepsTarget: stepsOf(details),
    startingPoint,
  };
};

export const blueprintRangesOf = (
  details: DocumentData,
  targets: NutritionTargets,
): BlueprintRanges => {
  const referenceKg = referenceWeightKgOf(details);
  const cap = proteinPerKgCapOf(healthScreeningOf(details));
  const proteinMax = cap ?? PROTEIN_PER_KG_RANGE.max;
  const proteinMin = cap ?? PROTEIN_PER_KG_RANGE.min;
  return {
    calories: {
      min: Math.round(targets.calories * CALORIE_FACTOR_RANGE.min),
      max: Math.round(targets.calories * CALORIE_FACTOR_RANGE.max),
    },
    proteinG: referenceKg === null ?
      {min: targets.proteinG, max: targets.proteinG} :
      {
        min: Math.round(referenceKg * proteinMin),
        max: Math.round(referenceKg * proteinMax),
      },
    waterMl: WATER_RANGE,
    sleepHours: SLEEP_RANGE,
    stepsTarget: STEPS_RANGE,
  };
};

export const targetEditsOf = (details: DocumentData): TargetEdits => {
  const edits = recordOf(details.targetEdits);
  const read = (key: keyof TargetEdits): number | undefined => {
    const value = numberOf(edits[key], NaN);
    return Number.isFinite(value) && value > 0 ? value : undefined;
  };
  return {
    calories: read("calories"),
    proteinG: read("proteinG"),
    waterMl: read("waterMl"),
    sleepHours: read("sleepHours"),
    stepsTarget: read("stepsTarget"),
  };
};

export const applyTargetEdits = (
  details: DocumentData,
  baseline: OnboardingBlueprint,
  targets: NutritionTargets,
  edits: TargetEdits,
): OnboardingBlueprint => {
  const ranges = blueprintRangesOf(details, targets);
  const referenceKg = referenceWeightKgOf(details);
  const calories = edits.calories === undefined ?
    targets.calories :
    within(edits.calories, ranges.calories);
  const proteinG = edits.proteinG === undefined ?
    targets.proteinG :
    within(edits.proteinG, ranges.proteinG);
  return {
    ...baseline,
    calorieFactor: targets.calories > 0 ?
      calories / targets.calories :
      baseline.calorieFactor,
    proteinPerKg: referenceKg === null || edits.proteinG === undefined ?
      baseline.proteinPerKg :
      proteinG / referenceKg,
    waterMl: edits.waterMl === undefined ?
      baseline.waterMl :
      roundTo(within(edits.waterMl, ranges.waterMl), WATER_STEP_ML),
    sleepHours: edits.sleepHours === undefined ?
      baseline.sleepHours :
      roundTo(within(edits.sleepHours, ranges.sleepHours), SLEEP_STEP),
    stepsTarget: edits.stepsTarget === undefined ?
      baseline.stepsTarget :
      roundTo(within(edits.stepsTarget, ranges.stepsTarget), STEPS_STEP),
  };
};

export const detailsWithBlueprint = (
  details: DocumentData,
  blueprint: OnboardingBlueprint,
): DocumentData => ({
  ...details,
  blueprint,
  targetsPermissions: {
    ...recordOf(details.targetsPermissions),
    waterTargetLiters: blueprint.waterMl / ML_PER_LITER,
    sleepTargetHours: blueprint.sleepHours,
    stepsTarget: blueprint.stepsTarget,
  },
});

const stableJson = (value: unknown): string => {
  if (Array.isArray(value)) return `[${value.map(stableJson).join(",")}]`;
  if (value !== null && typeof value === "object") {
    const entries = Object.entries(value as Record<string, unknown>)
      .filter(([, item]) => item !== undefined)
      .sort(([a], [b]) => a.localeCompare(b));
    return `{${entries
      .map(([key, item]) => `${JSON.stringify(key)}:${stableJson(item)}`)
      .join(",")}}`;
  }
  return JSON.stringify(value);
};

export const answersHashOf = (details: DocumentData): string =>
  hashKey(stableJson(Object.fromEntries(
    Object.entries(details)
      .filter(([key]) => !HASH_OMITTED_KEYS.includes(key)),
  )));
