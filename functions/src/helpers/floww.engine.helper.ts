import {addDaysToKey, daysBetweenKeys} from "../common/utils";

export type FlowState = "flow" | "steady" | "restore";
export type Confidence = "low" | "medium" | "high";
export type BodySignal = "hrv" | "sleep" | "restingHeartRate";
export type BodySource = "wearable" | "checkIn" | "performance";
export type Illness = "none" | "aboveNeck" | "belowNeck";
export type OutsideActivity = "none" | "some" | "fullSession";

export interface CheckIn {
  sleepHours?: number;
  sleepQuality?: number;
  energy?: number;
  soreness?: number;
  stress?: number;
  illness: Illness;
  outsideActivity?: OutsideActivity;
}

export interface HealthDay {
  date: string;
  steps: number;
  sleepMinutes: number;
  hrvMs: number | null;
  restingHeartRate: number | null;
  workoutMinutes: number;
  workoutTrimp?: number | null;
  syncedAtMs: number;
  hasData: boolean;
  checkIn: CheckIn | null;
}

export interface FoodDay {
  date: string;
  calories: number;
  proteinG: number;
  mealCount: number;
  qualityTotal: number;
}

export interface SessionLoad {
  date: string;
  minutes: number;
  creditShare: number;
  rpe?: number | null;
}

export interface FlowwInputs {
  today: string;
  nowMs: number;
  health: HealthDay[];
  foodDays: FoodDay[];
  waterMl: number;
  calorieTarget: number;
  proteinTarget: number;
  waterTargetMl: number;
  sleepNeedHours: number | null;
  stepsTarget: number | null;
  sessions: SessionLoad[];
  plannedMinutes: number | null;
  planDailyLoad: number | null;
  memberSince: string | null;
  recentStates: FlowState[];
  wakeState: FlowState | null;
}

export interface BodyReading {
  score: number | null;
  source: BodySource | null;
  hrv: number | null;
  sleep: number | null;
  restingHeartRate: number | null;
  warnings: BodySignal[];
  checkInCap: boolean;
  illness: boolean;
  aboveNeck: boolean;
}

export interface FlowwDay {
  score: number | null;
  state: FlowState;
  confidence: Confidence;
  body: BodyReading;
  fuel: number | null;
  fuelLogged: boolean;
  balance: number | null;
  loadRatio: number | null;
  spike: boolean;
  strainDebit: number;
  strainRatio: number | null;
  caps: string[];
  hardStop: boolean;
  learningDay: number | null;
}

export const RULES = {
  version: 2,
  bodyWeight: 0.5,
  fuelWeight: 0.25,
  balanceWeight: 0.25,
  flowFloor: 75,
  steadyFloor: 45,
  hrvWeight: 0.4,
  sleepWeight: 0.35,
  restingWeight: 0.25,
  top: 100,
  good: 80,
  fair: 55,
  poor: 30,
  warningPoints: 10,
  defaultSleepNeed: 8,
  warningSleepMinutes: 300,
  sleepGood: 85,
  sleepFair: 70,
  restingWindow: 14,
  restingGood: 3,
  restingFair: 5,
  restingPoor: 7,
  hrvWindow: 7,
  hrvBaseline: 60,
  hrvMinNights: 3,
  hrvSdNights: 14,
  hrvGoodSd: 0.5,
  hrvFairSd: 1,
  hrvPoorSd: 1.5,
  hrvNightWarningSd: 2,
  hrvTopPercent: 5,
  hrvGoodPercent: -5,
  hrvFairPercent: -15,
  hrvPoorPercent: -25,
  baselineMinValues: 3,
  staleHours: 36,
  energyPenalty: 15,
  sorenessPenalty: 10,
  checkInScale: 20,
  spamMargin: 15,
  noSessionCap: 75,
  lowItem: 2,
  minItem: 1,
  performanceTop: 75,
  performanceMid: 60,
  performanceLow: 40,
  performanceFull: 0.95,
  performanceReps: 0.8,
  performanceSessions: 2,
  proteinWeight: 0.4,
  caloriesWeight: 0.3,
  waterWeight: 0.2,
  qualityWeight: 0.1,
  proteinFull: 0.9,
  waterFull: 0.9,
  calorieBand: 15,
  calorieUnderZero: 25,
  calorieOverZero: 50,
  fuelLoggedShare: 0.5,
  maxQuality: 10,
  foodWindow: 3,
  loadWeight: 0.7,
  habitsWeight: 0.3,
  acuteLambda: 2 / 8,
  chronicLambda: 2 / 29,
  loadWindow: 42,
  planWindow: 28,
  ratioLow: 0.8,
  ratioHigh: 1.3,
  ratioSpike: 1.5,
  loadUnder: 80,
  loadHigh: 60,
  loadSpike: 20,
  habitWindow: 7,
  habitHitDays: 4,
  defaultSteps: 10000,
  effort: 6,
  trimpPerMinute: 2,
  plannedSessions: 5,
  defaultPlannedMinutes: 45,
  strainLight: 0.3,
  strainMid: 0.7,
  strainHeavy: 1.2,
  strainLightDebit: 10,
  strainMidDebit: 20,
  trainingDoneDebit: 30,
  learningDays: 14,
  loadHistoryDays: 7,
  breakDays: 5,
  restoreStreakDays: 2,
} as const;

const MS_PER_HOUR = 3600000;
const MINUTES_PER_HOUR = 60;

const round2 = (value: number): number => Math.round(value * 100) / 100;

const mean = (values: number[]): number =>
  values.reduce((a, b) => a + b, 0) / values.length;

const sd = (values: number[], average: number): number => {
  if (values.length < 2) return 0;
  const variance = values.reduce(
    (total, v) => total + (v - average) * (v - average), 0) /
    (values.length - 1);
  return Math.sqrt(variance);
};

const share = (ratio: number): number =>
  Number.isFinite(ratio) ? Math.round(Math.min(Math.max(ratio, 0), 1) * 100) :
    0;

const rankOf = (state: FlowState): number =>
  state === "restore" ? 0 : state === "steady" ? 1 : 2;

export const stateOfScore = (score: number): FlowState => {
  if (score >= RULES.flowFloor) return "flow";
  if (score >= RULES.steadyFloor) return "steady";
  return "restore";
};

const lower = (a: FlowState, b: FlowState): FlowState =>
  rankOf(a) <= rankOf(b) ? a : b;

const between = (
  health: HealthDay[],
  from: string,
  to: string,
): HealthDay[] => health.filter((log) => log.date >= from && log.date <= to);

export const logOn = (health: HealthDay[], day: string): HealthDay | null =>
  health.find((log) => log.date === day) ?? null;

export const sleepPointsOf = (minutes: number, needHours: number): number => {
  if (minutes < RULES.warningSleepMinutes) return RULES.warningPoints;
  const percent = Math.round(minutes / (needHours * MINUTES_PER_HOUR) * 100);
  if (percent >= 100) return RULES.top;
  if (percent >= RULES.sleepGood) return RULES.good;
  if (percent >= RULES.sleepFair) return RULES.fair;
  return RULES.poor;
};

export const restingPointsOf = (delta: number): number => {
  if (delta <= 0) return RULES.top;
  if (delta <= RULES.restingGood) return RULES.good;
  if (delta <= RULES.restingFair) return RULES.fair;
  if (delta <= RULES.restingPoor) return RULES.poor;
  return RULES.warningPoints;
};

export const hrvPointsOfSd = (under: number): number => {
  if (under <= 0) return RULES.top;
  if (under <= RULES.hrvGoodSd) return RULES.good;
  if (under <= RULES.hrvFairSd) return RULES.fair;
  if (under <= RULES.hrvPoorSd) return RULES.poor;
  return RULES.warningPoints;
};

export const hrvPointsOfPercent = (change: number): number => {
  if (change >= RULES.hrvTopPercent) return RULES.top;
  if (change >= RULES.hrvGoodPercent) return RULES.good;
  if (change >= RULES.hrvFairPercent) return RULES.fair;
  if (change >= RULES.hrvPoorPercent) return RULES.poor;
  return RULES.warningPoints;
};

export const combineBody = (
  hrv: number | null,
  sleep: number | null,
  resting: number | null,
): number => {
  let total = 0;
  let weight = 0;
  const add = (points: number | null, part: number) => {
    if (points === null) return;
    total += points * part;
    weight += part;
  };
  add(hrv, RULES.hrvWeight);
  add(sleep, RULES.sleepWeight);
  add(resting, RULES.restingWeight);
  return weight === 0 ? 0 : Math.round(total / weight);
};

const hrvOn = (
  health: HealthDay[],
  day: string,
): {points: number; warning: boolean} | null => {
  const nights = between(
    health, addDaysToKey(day, -(RULES.hrvBaseline - 1)), day)
    .filter((log) => (log.hrvMs ?? 0) > 0);
  const windowStart = addDaysToKey(day, -(RULES.hrvWindow - 1));
  const window = nights.filter((night) => night.date >= windowStart);
  if (window.length < RULES.hrvMinNights) return null;

  const recentRaw = mean(window.map((night) => night.hrvMs as number));
  const earlier = nights
    .filter((night) => night.date < windowStart)
    .map((night) => night.hrvMs as number);
  const baselineRaw = earlier.length >= RULES.hrvMinNights ?
    mean(earlier) :
    mean(nights.map((night) => night.hrvMs as number));
  const changePercent = Math.round((recentRaw / baselineRaw - 1) * 100);

  if (nights.length < RULES.hrvSdNights) {
    const points = hrvPointsOfPercent(changePercent);
    return {points, warning: points === RULES.warningPoints};
  }

  const logs = nights.map((night) => Math.log(night.hrvMs as number));
  const average = mean(logs);
  const deviation = sd(logs, average);
  const recent = mean(window.map((night) => Math.log(night.hrvMs as number)));
  const under = deviation === 0 ? 0 : round2((average - recent) / deviation);
  let points = hrvPointsOfSd(under);
  const tonight = logOn(health, day)?.hrvMs ?? 0;
  if (tonight > 0 && deviation > 0) {
    const nightUnder = round2((average - Math.log(tonight)) / deviation);
    if (nightUnder > RULES.hrvNightWarningSd) points = RULES.warningPoints;
  }
  return {points, warning: points === RULES.warningPoints};
};

interface Signals {
  hrv: number | null;
  sleep: number | null;
  resting: number | null;
  warnings: BodySignal[];
}

const NO_SIGNALS: Signals = {
  hrv: null, sleep: null, resting: null, warnings: [],
};

const hasSignals = (signals: Signals): boolean =>
  signals.hrv !== null || signals.sleep !== null || signals.resting !== null;

const signalsOn = (inputs: FlowwInputs, day: string): Signals => {
  const log = logOn(inputs.health, day);
  if (!log) return NO_SIGNALS;
  const warnings: BodySignal[] = [];

  let sleep: number | null = null;
  if (log.sleepMinutes > 0) {
    sleep = sleepPointsOf(
      log.sleepMinutes, inputs.sleepNeedHours ?? RULES.defaultSleepNeed);
    if (sleep === RULES.warningPoints) warnings.push("sleep");
  }

  let resting: number | null = null;
  const rhr = log.restingHeartRate ?? 0;
  if (rhr > 0) {
    const prior = between(
      inputs.health,
      addDaysToKey(day, -RULES.restingWindow),
      addDaysToKey(day, -1),
    ).map((entry) => entry.restingHeartRate ?? 0).filter((v) => v > 0);
    if (prior.length >= RULES.baselineMinValues) {
      resting = restingPointsOf(Math.round(rhr - mean(prior)));
      if (resting === RULES.warningPoints) warnings.push("restingHeartRate");
    }
  }

  const hrv = hrvOn(inputs.health, day);
  if (hrv?.warning) warnings.push("hrv");

  return {hrv: hrv?.points ?? null, sleep, resting, warnings};
};

const answersOf = (checkIn: CheckIn): number[] =>
  [checkIn.sleepHours, checkIn.sleepQuality, checkIn.energy, checkIn.soreness,
    checkIn.stress].filter((v): v is number => typeof v === "number");

export const performanceOf = (
  sessions: SessionLoad[],
  today: string,
): number | null => {
  const last = sessions
    .filter((session) => session.date <= today)
    .sort((a, b) => b.date.localeCompare(a.date))
    .slice(0, RULES.performanceSessions);
  if (last.length === 0) return null;
  const average = round2(
    last.reduce((total, s) => total + s.creditShare, 0) / last.length);
  if (average >= RULES.performanceFull) return RULES.performanceTop;
  if (average >= RULES.performanceReps) return RULES.performanceMid;
  return RULES.performanceLow;
};

const isStale = (log: HealthDay, nowMs: number): boolean =>
  Math.floor((nowMs - log.syncedAtMs) / MS_PER_HOUR) > RULES.staleHours;

export const bodyOf = (inputs: FlowwInputs): BodyReading => {
  const log = logOn(inputs.health, inputs.today);
  const fresh = log !== null && !isStale(log, inputs.nowMs);
  const signals = fresh ? signalsOn(inputs, inputs.today) : NO_SIGNALS;
  const checkIn = log?.checkIn ?? null;
  const illness = checkIn?.illness ?? "none";
  const base = {
    illness: illness === "belowNeck",
    aboveNeck: illness === "aboveNeck",
  };

  if (hasSignals(signals)) {
    let penalty = 0;
    if (checkIn?.energy !== undefined && checkIn.energy <= RULES.lowItem) {
      penalty += RULES.energyPenalty;
    }
    if (checkIn?.soreness !== undefined &&
      checkIn.soreness <= RULES.lowItem) {
      penalty += RULES.sorenessPenalty;
    }
    return {
      ...base,
      score: Math.max(
        0, combineBody(signals.hrv, signals.sleep, signals.resting) - penalty),
      source: "wearable",
      hrv: signals.hrv,
      sleep: signals.sleep,
      restingHeartRate: signals.resting,
      warnings: signals.warnings,
      checkInCap: checkIn ? answersOf(checkIn).includes(RULES.minItem) : false,
    };
  }

  if (checkIn && answersOf(checkIn).length === 5) {
    const answers = answersOf(checkIn);
    const raw = Math.round(mean(answers) * RULES.checkInScale);
    const performance = performanceOf(inputs.sessions, inputs.today);
    const cap = performance === null ?
      RULES.noSessionCap :
      performance + RULES.spamMargin;
    return {
      ...base,
      score: Math.min(raw, cap),
      source: "checkIn",
      hrv: null,
      sleep: null,
      restingHeartRate: null,
      warnings: checkIn.sleepHours === RULES.minItem ? ["sleep"] : [],
      checkInCap: answers.includes(RULES.minItem),
    };
  }

  const performance = performanceOf(inputs.sessions, inputs.today);
  return {
    ...base,
    score: performance,
    source: performance === null ? null : "performance",
    hrv: null,
    sleep: null,
    restingHeartRate: null,
    warnings: [],
    checkInCap: false,
  };
};

const warningsOn = (inputs: FlowwInputs, day: string): BodySignal[] => {
  const log = logOn(inputs.health, day);
  if (!log) return [];
  const signals = signalsOn(inputs, day);
  const warnings = [...signals.warnings];
  if (!hasSignals(signals) && log.checkIn?.sleepHours === RULES.minItem) {
    warnings.push("sleep");
  }
  return warnings;
};

const foodDayOn = (inputs: FlowwInputs, day: string): FoodDay | null =>
  inputs.foodDays.find((food) => food.date === day) ?? null;

const isLogged = (day: FoodDay, target: number): boolean =>
  day.calories >= target * RULES.fuelLoggedShare;

export const caloriePointsOf = (calories: number, target: number): number => {
  const percent = Math.round((calories / target - 1) * 100);
  if (Math.abs(percent) <= RULES.calorieBand) return 100;
  if (percent < 0) {
    if (-percent >= RULES.calorieUnderZero) return 0;
    return Math.round((RULES.calorieUnderZero + percent) /
      (RULES.calorieUnderZero - RULES.calorieBand) * 100);
  }
  if (percent >= RULES.calorieOverZero) return 0;
  return Math.round((RULES.calorieOverZero - percent) /
    (RULES.calorieOverZero - RULES.calorieBand) * 100);
};

export const fuelOf = (
  inputs: FlowwInputs,
): {score: number | null; logged: boolean} => {
  const target = inputs.calorieTarget;
  if (target <= 0) return {score: null, logged: false};
  const day = foodDayOn(inputs, inputs.today);
  if (!day || !isLogged(day, target)) return {score: null, logged: false};

  let total = 0;
  let weight = 0;
  const add = (points: number | null, part: number) => {
    if (points === null) return;
    total += points * part;
    weight += part;
  };
  add(inputs.proteinTarget > 0 ?
    share(day.proteinG / (inputs.proteinTarget * RULES.proteinFull)) :
    null, RULES.proteinWeight);
  add(caloriePointsOf(day.calories, target), RULES.caloriesWeight);
  add(inputs.waterTargetMl > 0 ?
    share(inputs.waterMl / (inputs.waterTargetMl * RULES.waterFull)) :
    null, RULES.waterWeight);
  add(day.mealCount > 0 ?
    share(day.qualityTotal / day.mealCount / RULES.maxQuality) :
    null, RULES.qualityWeight);
  return {score: Math.round(total / weight), logged: true};
};

export const foodRecent = (inputs: FlowwInputs): boolean => {
  if (inputs.calorieTarget <= 0) {
    return inputs.foodDays.some((day) => day.mealCount > 0);
  }
  const from = addDaysToKey(inputs.today, -(RULES.foodWindow - 1));
  return inputs.foodDays.some((day) =>
    day.date >= from && day.date <= inputs.today &&
    isLogged(day, inputs.calorieTarget));
};

export const loadPointsOf = (ratio: number): number => {
  if (ratio > RULES.ratioSpike) return RULES.loadSpike;
  if (ratio > RULES.ratioHigh) return RULES.loadHigh;
  if (ratio < RULES.ratioLow) return RULES.loadUnder;
  return RULES.top;
};

export const sessionLoadOf = (session: SessionLoad): number =>
  session.minutes * (session.rpe ?? RULES.effort);

const extraLoadOf = (log: HealthDay | null, minutes: number): number => {
  const wearable = log?.workoutMinutes ?? 0;
  const extra = Math.max(0, wearable - minutes);
  if (extra <= 0) return 0;
  const trimp = log?.workoutTrimp ?? 0;
  if (trimp > 0 && wearable > 0) {
    return trimp * extra / wearable * RULES.effort / RULES.trimpPerMinute;
  }
  return extra * RULES.effort;
};

const dailyLoadOf = (inputs: FlowwInputs, day: string): number => {
  const sessions = inputs.sessions.filter((session) => session.date === day);
  const minutes = sessions.reduce((total, s) => total + s.minutes, 0);
  const load = sessions.reduce((total, s) => total + sessionLoadOf(s), 0);
  return load + extraLoadOf(logOn(inputs.health, day), minutes);
};

export const loadRatioOf = (inputs: FlowwInputs): number | null => {
  const seed = inputs.planDailyLoad ?? 0;
  let acute = seed;
  let chronic = seed;
  let firstLoad: string | null = null;
  for (let offset = RULES.loadWindow; offset >= 1; offset--) {
    const day = addDaysToKey(inputs.today, -offset);
    const load = dailyLoadOf(inputs, day);
    if (load > 0 && firstLoad === null) firstLoad = day;
    acute = RULES.acuteLambda * load + (1 - RULES.acuteLambda) * acute;
    chronic = RULES.chronicLambda * load + (1 - RULES.chronicLambda) * chronic;
  }
  if (firstLoad === null && seed <= 0) return null;

  const plan = inputs.planDailyLoad;
  const young = firstLoad === null ||
    daysBetweenKeys(firstLoad, inputs.today) < RULES.planWindow;
  if (young) {
    let floor = 0;
    if (plan !== null && plan > 0) {
      floor = plan;
    } else if (firstLoad !== null) {
      const days = daysBetweenKeys(firstLoad, inputs.today);
      if (days > 0) {
        let total = 0;
        for (let offset = days; offset >= 1; offset--) {
          total += dailyLoadOf(inputs, addDaysToKey(inputs.today, -offset));
        }
        floor = total / days;
      }
    }
    chronic = Math.max(chronic, floor);
  }
  if (chronic <= 0) return null;
  return Math.round(acute / chronic * 100) / 100;
};

const habitsOf = (inputs: FlowwInputs): number | null => {
  const target = inputs.stepsTarget ?? RULES.defaultSteps;
  let tracked = 0;
  let hits = 0;
  for (let offset = 1; offset <= RULES.habitWindow; offset++) {
    const log = logOn(inputs.health, addDaysToKey(inputs.today, -offset));
    if (!log || log.steps <= 0) continue;
    tracked++;
    if (log.steps >= target) hits++;
  }
  if (tracked === 0) return null;
  return Math.round(Math.min(1, hits / RULES.habitHitDays) * 100);
};

export const balanceOf = (
  inputs: FlowwInputs,
): {score: number | null; ratio: number | null; spike: boolean} => {
  const ratio = loadRatioOf(inputs);
  const load = ratio === null ? null : loadPointsOf(ratio);
  const habits = habitsOf(inputs);
  let total = 0;
  let weight = 0;
  if (load !== null) {
    total += load * RULES.loadWeight;
    weight += RULES.loadWeight;
  }
  if (habits !== null) {
    total += habits * RULES.habitsWeight;
    weight += RULES.habitsWeight;
  }
  if (weight === 0) return {score: null, ratio: null, spike: false};
  return {
    score: Math.round(total / weight),
    ratio,
    spike: ratio !== null && ratio > RULES.ratioSpike,
  };
};

export const debitOf = (ratio: number): number => {
  if (ratio < RULES.strainLight) return 0;
  if (ratio < RULES.strainMid) return RULES.strainLightDebit;
  if (ratio <= RULES.strainHeavy) return RULES.strainMidDebit;
  return RULES.trainingDoneDebit;
};

const recentSessionsOf = (inputs: FlowwInputs): SessionLoad[] =>
  inputs.sessions
    .filter((session) => session.date < inputs.today)
    .sort((a, b) => b.date.localeCompare(a.date))
    .slice(0, RULES.plannedSessions);

const plannedLoadOf = (inputs: FlowwInputs): number => {
  const recent = recentSessionsOf(inputs);
  if (recent.length > 0) {
    const load = recent.reduce((t, s) => t + sessionLoadOf(s), 0) /
      recent.length;
    if (load > 0) return load;
  }
  const planned = inputs.plannedMinutes ?? RULES.defaultPlannedMinutes;
  return Math.max(1, planned) * RULES.effort;
};

const plannedTrimpOf = (inputs: FlowwInputs): number => {
  const recent = recentSessionsOf(inputs);
  if (recent.length > 0) {
    const minutes = recent.reduce((t, s) => t + s.minutes, 0) /
      recent.length;
    if (minutes > 0) return minutes * RULES.trimpPerMinute;
  }
  const planned = inputs.plannedMinutes ?? RULES.defaultPlannedMinutes;
  return Math.max(1, planned) * RULES.trimpPerMinute;
};

export const strainOf = (
  inputs: FlowwInputs,
): {debit: number; ratio: number | null} => {
  const log = logOn(inputs.health, inputs.today);
  const fresh = log !== null && !isStale(log, inputs.nowMs);
  const sessionMinutes = inputs.sessions
    .filter((session) => session.date === inputs.today)
    .reduce((total, session) => total + session.minutes, 0);
  const wearable = fresh && log ? log.workoutMinutes : 0;
  const unplanned = Math.max(0, wearable - sessionMinutes);

  let debit = 0;
  let ratio: number | null = null;
  if (unplanned > 0 && log) {
    const trimp = log.workoutTrimp ?? 0;
    const raw = trimp > 0 && wearable > 0 ?
      trimp * unplanned / wearable / plannedTrimpOf(inputs) :
      unplanned * RULES.effort / plannedLoadOf(inputs);
    ratio = Math.round(raw * 100) / 100;
    debit = debitOf(ratio);
  }
  const outside = log?.checkIn?.outsideActivity;
  if (outside === "fullSession") {
    debit = RULES.trainingDoneDebit;
  } else if (outside === "some") {
    debit = Math.max(debit, RULES.strainLightDebit);
  }
  return {debit, ratio};
};

export const scoreOf = (
  body: number | null,
  fuel: number | null,
  balance: number | null,
  debit = 0,
): number | null => {
  let total = 0;
  let weight = 0;
  const add = (value: number | null, part: number) => {
    if (value === null) return;
    total += value * part;
    weight += part;
  };
  add(body, RULES.bodyWeight);
  add(fuel, RULES.fuelWeight);
  add(balance, RULES.balanceWeight);
  if (weight === 0) return null;
  return Math.min(Math.max(Math.round(total / weight - debit), 0), 100);
};

const hasLoadHistory = (inputs: FlowwInputs): boolean => {
  const from = addDaysToKey(inputs.today, -RULES.loadHistoryDays);
  const recent = (day: string) => day >= from && day <= inputs.today;
  return inputs.sessions.some((session) => recent(session.date)) ||
    inputs.health.some((log) => recent(log.date) && log.hasData);
};

const confidenceOf = (inputs: FlowwInputs, body: BodyReading): Confidence => {
  if (body.source === "performance") return "low";
  const bodyData = body.source === "wearable" || body.source === "checkIn";
  const count = [bodyData, foodRecent(inputs), hasLoadHistory(inputs)]
    .filter(Boolean).length;
  if (count === 3) return "high";
  if (count === 2) return "medium";
  return "low";
};

const learningDayOf = (inputs: FlowwInputs): number | null => {
  const recovery = inputs.health
    .filter((log) => log.sleepMinutes > 0 || (log.hrvMs ?? 0) > 0 ||
      (log.restingHeartRate ?? 0) > 0)
    .map((log) => log.date)
    .sort();
  const start = recovery[0] ?? inputs.memberSince;
  if (!start) return null;
  const day = daysBetweenKeys(start, inputs.today) + 1;
  if (day > RULES.learningDays) return null;
  return Math.min(Math.max(day, 1), RULES.learningDays);
};

const isBackFromBreak = (inputs: FlowwInputs): boolean => {
  let last: string | null = null;
  for (const session of inputs.sessions) {
    if (session.date >= inputs.today) return false;
    if (last === null || session.date > last) last = session.date;
  }
  if (last === null) return false;
  return daysBetweenKeys(last, inputs.today) >= RULES.breakDays;
};

export const resolveFloww = (inputs: FlowwInputs): FlowwDay => {
  const body = bodyOf(inputs);
  const fuel = fuelOf(inputs);
  const balance = balanceOf(inputs);
  const strain = strainOf(inputs);
  const score = scoreOf(body.score, fuel.score, balance.score, strain.debit);

  const yesterdayWarnings = warningsOn(inputs, addDaysToKey(inputs.today, -1));
  const sameWarning = body.warnings.some((w) => yesterdayWarnings.includes(w));
  const hardStop = body.illness || body.warnings.length >= 2 || sameWarning;
  const confidence = confidenceOf(inputs, body);
  const recentFood = foodRecent(inputs);

  const caps: string[] = [];
  let state: FlowState = score === null ?
    "steady" :
    body.score === null ?
      stateOfScore(score) :
      lower(stateOfScore(score), stateOfScore(body.score));
  if (score === null) caps.push("noData");

  const cap = (reason: string, ceiling: FlowState) => {
    if (rankOf(state) <= rankOf(ceiling)) return;
    state = ceiling;
    caps.push(reason);
  };

  if (body.warnings.length > 0) cap("warning", "steady");
  if (body.checkInCap) cap("checkInLow", "steady");
  if (body.aboveNeck) cap("aboveNeck", "steady");
  if (balance.spike) cap("loadSpike", "steady");
  if (!recentFood) cap("noFood", "steady");
  if (confidence !== "high") cap("lowConfidence", "steady");
  if (inputs.memberSince &&
    daysBetweenKeys(inputs.memberSince, inputs.today) <= 0) {
    cap("firstDay", "steady");
  }
  if (isBackFromBreak(inputs)) cap("backFromBreak", "steady");

  if (hardStop) {
    if (state !== "restore") caps.push("hardStop");
    state = "restore";
  } else if (state === "restore") {
    const recent = inputs.recentStates.slice(0, RULES.restoreStreakDays);
    if (recent.length === RULES.restoreStreakDays &&
      recent.every((value) => value === "restore")) {
      state = "steady";
      caps.push("restoreStreak");
    }
  }

  const wake = inputs.wakeState;
  if (wake && rankOf(state) > rankOf(wake) + 1) {
    state = wake === "restore" ? "steady" : "flow";
    caps.push("riseLimit");
  }

  return {
    score,
    state,
    confidence,
    body,
    fuel: fuel.score,
    fuelLogged: fuel.logged,
    balance: balance.score,
    loadRatio: balance.ratio,
    spike: balance.spike,
    strainDebit: strain.debit,
    strainRatio: strain.ratio,
    caps,
    hardStop,
    learningDay: learningDayOf(inputs),
  };
};
