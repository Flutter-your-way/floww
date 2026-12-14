import {DocumentData} from "firebase-admin/firestore";
import {
  addDaysToKey,
  daysBetweenKeys,
  numberOf,
  recordOf,
} from "../common/utils";

export interface NutritionAdapt {
  maintenanceKcal: number | null;
  boost: number;
  boostedOn: string | null;
  holdUntil: string | null;
  holdReason: string | null;
  deficitSince: string | null;
  lastReview: string | null;
  breakOfferedOn: string | null;
}

export interface WeightPoint {
  date: string;
  kg: number;
}

export interface NutritionReviewInput {
  today: string;
  intake: Record<string, number>;
  weights: WeightPoint[];
  lowRecoveryDays: number;
  floor: number;
  maintenance: number;
  inDeficit: boolean;
  adapt: NutritionAdapt;
}

export interface NutritionReview {
  adapt: NutritionAdapt;
  messages: string[];
  changed: boolean;
}

export const ADAPT_RULES = {
  windowDays: 7,
  underFloorDays: 3,
  holdDays: 14,
  fastLossShare: 0.01,
  boostStep: 1.1,
  maxBoost: 1.3,
  lowRecoveryDays: 3,
  deficitBreakDays: 84,
  reviewDays: 14,
  loggedShare: 0.8,
  minWeighInsPerWeek: 3,
  kcalPerKg: 7700,
  maxStepKcal: 150,
};

export const EMPTY_ADAPT: NutritionAdapt = {
  maintenanceKcal: null,
  boost: 1,
  boostedOn: null,
  holdUntil: null,
  holdReason: null,
  deficitSince: null,
  lastReview: null,
  breakOfferedOn: null,
};

const stringOrNull = (value: unknown): string | null =>
  typeof value === "string" && value.length > 0 ? value : null;

export const nutritionAdaptOf = (details: DocumentData): NutritionAdapt => {
  const stored = recordOf(details.nutritionAdapt);
  const maintenance = numberOf(stored.maintenanceKcal, NaN);
  const boost = numberOf(stored.boost, 1);
  return {
    maintenanceKcal: Number.isFinite(maintenance) && maintenance > 0 ?
      maintenance :
      null,
    boost: boost > 0 ? boost : 1,
    boostedOn: stringOrNull(stored.boostedOn),
    holdUntil: stringOrNull(stored.holdUntil),
    holdReason: stringOrNull(stored.holdReason),
    deficitSince: stringOrNull(stored.deficitSince),
    lastReview: stringOrNull(stored.lastReview),
    breakOfferedOn: stringOrNull(stored.breakOfferedOn),
  };
};

export const isHolding = (adapt: NutritionAdapt, today: string): boolean =>
  adapt.holdUntil !== null && today <= adapt.holdUntil;

const averageWeight = (
  weights: WeightPoint[],
  from: string,
  to: string,
): number | null => {
  const inside = weights.filter((point) =>
    point.date >= from && point.date <= to && point.kg > 0);
  if (inside.length === 0) return null;
  return inside.reduce((total, point) => total + point.kg, 0) / inside.length;
};

const weekAverage = (
  weights: WeightPoint[],
  today: string,
  weeksBack: number,
): number | null => {
  const end = addDaysToKey(today, -weeksBack * ADAPT_RULES.windowDays);
  const start = addDaysToKey(end, -(ADAPT_RULES.windowDays - 1));
  return averageWeight(weights, start, end);
};

const losingFast = (weights: WeightPoint[], today: string): boolean => {
  const averages = [0, 1, 2].map((week) => weekAverage(weights, today, week));
  if (averages.some((value) => value === null)) return false;
  const [current, previous, earlier] = averages as number[];
  const share = (from: number, to: number) => (from - to) / from;
  return share(previous, current) > ADAPT_RULES.fastLossShare &&
    share(earlier, previous) > ADAPT_RULES.fastLossShare;
};

const daysIn = (today: string, days: number): string[] =>
  Array.from({length: days}, (_, index) => addDaysToKey(today, -index));

export const adaptiveEstimateOf = (
  input: NutritionReviewInput,
): number | null => {
  const days = daysIn(input.today, ADAPT_RULES.reviewDays);
  const logged = days.filter((day) => (input.intake[day] ?? 0) > 0);
  if (logged.length < ADAPT_RULES.loggedShare * ADAPT_RULES.reviewDays) {
    return null;
  }
  const weighIns = input.weights.filter((point) =>
    point.date > addDaysToKey(input.today, -ADAPT_RULES.reviewDays) &&
    point.date <= input.today).length;
  const weeks = ADAPT_RULES.reviewDays / ADAPT_RULES.windowDays;
  if (weighIns < ADAPT_RULES.minWeighInsPerWeek * weeks) return null;
  const current = weekAverage(input.weights, input.today, 0);
  const previous = weekAverage(input.weights, input.today, 1);
  if (current === null || previous === null) return null;
  const intake = logged.reduce((total, day) => total + input.intake[day], 0) /
    logged.length;
  const weeklyChange = current - previous;
  return Math.round(
    intake - weeklyChange * ADAPT_RULES.kcalPerKg / ADAPT_RULES.windowDays);
};

export const reviewNutrition = (
  input: NutritionReviewInput,
): NutritionReview => {
  const {today} = input;
  const adapt: NutritionAdapt = {...input.adapt};
  const messages: string[] = [];
  const holding = isHolding(adapt, today);

  const week = daysIn(today, ADAPT_RULES.windowDays);
  const underFloor = week.filter((day) => {
    const kcal = input.intake[day] ?? 0;
    return kcal > 0 && kcal < input.floor;
  }).length;
  if (!holding && underFloor >= ADAPT_RULES.underFloorDays) {
    adapt.holdUntil = addDaysToKey(today, ADAPT_RULES.holdDays);
    adapt.holdReason = "underFloor";
    messages.push(
      `You ate under ${input.floor} kcal on ${underFloor} of the last 7 ` +
      "days, so WAVE set your calories to maintenance for 2 weeks. It is " +
      "worth a chat with a dietitian or your doctor.");
  } else if (!holding && input.inDeficit &&
    input.lowRecoveryDays >= ADAPT_RULES.lowRecoveryDays) {
    adapt.holdUntil = addDaysToKey(today, ADAPT_RULES.holdDays);
    adapt.holdReason = "dietBreak";
    messages.push(
      `Recovery was Low on ${input.lowRecoveryDays} of the last 7 mornings ` +
      "while you were in a deficit, so WAVE is giving you a 2-week diet " +
      "break at maintenance.");
  }

  const boostDue = adapt.boostedOn === null ||
    daysBetweenKeys(adapt.boostedOn, today) >= ADAPT_RULES.reviewDays;
  if (input.inDeficit && boostDue && losingFast(input.weights, today) &&
    adapt.boost < ADAPT_RULES.maxBoost) {
    adapt.boost = Math.min(
      Math.round(adapt.boost * ADAPT_RULES.boostStep * 100) / 100,
      ADAPT_RULES.maxBoost);
    adapt.boostedOn = today;
    messages.push(
      "You lost more than 1% of your body weight two weeks running, so " +
      "WAVE raised your calories by 10% to protect muscle and energy.");
  }

  if (input.inDeficit) {
    adapt.deficitSince = adapt.deficitSince ?? today;
    const long = daysBetweenKeys(adapt.deficitSince, today) >=
      ADAPT_RULES.deficitBreakDays;
    const offeredRecently = adapt.breakOfferedOn !== null &&
      daysBetweenKeys(adapt.breakOfferedOn, today) <
        ADAPT_RULES.deficitBreakDays;
    if (long && !offeredRecently) {
      adapt.breakOfferedOn = today;
      messages.push(
        "You have been in a calorie deficit for 12 weeks. A 1–2 week break " +
        "at maintenance often makes the next block easier. Ask WAVE to " +
        "start one whenever you like.");
    }
  } else {
    adapt.deficitSince = null;
  }

  const reviewDue = adapt.lastReview === null ||
    daysBetweenKeys(adapt.lastReview, today) >= ADAPT_RULES.reviewDays;
  if (reviewDue) {
    const estimate = adaptiveEstimateOf(input);
    if (estimate !== null) {
      const current = adapt.maintenanceKcal ?? input.maintenance;
      const step = Math.max(-ADAPT_RULES.maxStepKcal,
        Math.min(ADAPT_RULES.maxStepKcal, estimate - current));
      adapt.maintenanceKcal = Math.max(Math.round(current + step), input.floor);
      adapt.lastReview = today;
    }
  }

  const changed = JSON.stringify(adapt) !== JSON.stringify(input.adapt);
  return {adapt, messages, changed};
};
