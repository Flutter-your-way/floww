import {DocumentData} from "firebase-admin/firestore";
import {listOf, recordOf} from "../common/utils";
import {RULES, scoreOf} from "./floww.engine.helper";

export interface StartingPoint {
  body: number | null;
  fuel: number | null;
  balance: number | null;
  score: number;
  scoreDose: number;
  recentDose: number;
  week1Dose: number;
  foundationBlock: boolean;
  bodyFromHistory: boolean;
}

const ENERGY: Record<string, number> = {
  "Very Low": 1,
  "Low": 2,
  "Average": 3,
  "High": 4,
  "Very High": 5,
};

const STRESS: Record<string, number> = {
  "Very Low": 5,
  "Low": 4,
  "Moderate": 3,
  "High": 2,
  "Very High": 1,
};

const SLEEP_QUALITY: Record<string, number> = {
  Poor: 1,
  Fair: 2,
  Good: 4,
  Excellent: 5,
};

const EATING: Record<string, number> = {
  "On track": 85,
  "Mostly okay": 70,
  "All over the place": 50,
  "I often skip meals or eat very little": 35,
};

const RECENT_SESSIONS: Record<string, number> = {
  "0 days": 0,
  "1–4 days": 2.5,
  "5–12 days": 8.5,
  "13+ days": 15,
};

const RECENT_DOSE: Record<string, number> = {
  "0 days": 0.6,
  "1–4 days": 0.7,
};

const HABITS: Record<string, number> = {
  "Sedentary": 25,
  "Lightly Active": 50,
  "Active": 75,
  "Very Active": 90,
};

const LOAD_WEIGHT = 0.7;
const HABIT_WEIGHT = 0.3;
const WEEKS = 4;
const SPORT_SESSIONS_PER_DAY = 4;
const FULL_DOSE = 1;
const STEADY_DOSE = 0.8;
export const FOUNDATION_DOSE = 0.6;
const MINUTES_PER_HOUR = 60;
const MINUTES_PER_DAY = 24 * MINUTES_PER_HOUR;
const DEFAULT_PLANNED_SESSIONS = 3;

const textOf = (value: unknown): string =>
  typeof value === "string" ? value.trim() : "";

const minutesOf = (value: unknown): number | null => {
  const match = /^(\d{1,2}):(\d{2})$/.exec(textOf(value));
  if (!match) return null;
  return Number(match[1]) * MINUTES_PER_HOUR + Number(match[2]);
};

export const sleepHoursItemOf = (hours: number): number => {
  if (hours < 5) return 1;
  if (hours < 6) return 2;
  if (hours < 7) return 3;
  if (hours < 8) return 4;
  return 5;
};

const sleptHoursOf = (goals: Record<string, unknown>): number | null => {
  const sleep = minutesOf(goals.sleepTime);
  const wake = minutesOf(goals.wakeTime);
  if (sleep === null || wake === null) return null;
  return ((wake - sleep) % MINUTES_PER_DAY + MINUTES_PER_DAY) %
    MINUTES_PER_DAY / MINUTES_PER_HOUR;
};

export const answerBodyOf = (details: DocumentData): number | null => {
  const flo = recordOf(details.floState);
  const goals = recordOf(details.goalsActivity);
  const hours = sleptHoursOf(goals);
  const items = [
    ENERGY[textOf(flo.morningEnergy)],
    STRESS[textOf(flo.stressLevel)],
    SLEEP_QUALITY[textOf(flo.sleepQuality)],
    hours === null ? undefined : sleepHoursItemOf(hours),
  ].filter((item): item is number => typeof item === "number");
  if (items.length === 0) return null;
  const average = items.reduce((a, b) => a + b, 0) / items.length;
  return Math.round(average * RULES.checkInScale);
};

export const fuelOf = (details: DocumentData): number | null =>
  EATING[textOf(recordOf(details.healthDiet).eatingNow)] ?? null;

export const plannedSessionsOf = (details: DocumentData): number => {
  const setup = recordOf(details.trainingSetup);
  const days = listOf(setup.trainingDays).length;
  if (days > 0) return days;
  for (const key of ["gymDetails", "calisthenicsDetails", "yogaDetails"]) {
    const section = recordOf(details[key]);
    const list = listOf(section.trainingDays ?? section.practiceDays);
    if (list.length > 0) return list.length;
  }
  return DEFAULT_PLANNED_SESSIONS;
};

export const loadPointsOf = (ratio: number): number => {
  const rounded = Math.round(ratio * 100) / 100;
  if (rounded > RULES.ratioSpike) return RULES.loadSpike;
  if (rounded > RULES.ratioHigh) return RULES.loadHigh;
  if (rounded < RULES.ratioLow) return RULES.loadUnder;
  return RULES.top;
};

export const balanceOf = (details: DocumentData): number | null => {
  const goals = recordOf(details.goalsActivity);
  const sessions = RECENT_SESSIONS[textOf(goals.recentTraining)];
  const habits = HABITS[textOf(goals.activityLevel)];
  let total = 0;
  let weight = 0;
  if (sessions !== undefined) {
    const sport = textOf(goals.sport);
    const sportDays = sport && sport !== "No" ?
      listOf(goals.sportDays).length :
      0;
    const perWeek = (sessions + sportDays * SPORT_SESSIONS_PER_DAY) / WEEKS;
    const ratio = perWeek / plannedSessionsOf(details);
    total += loadPointsOf(ratio) * LOAD_WEIGHT;
    weight += LOAD_WEIGHT;
  }
  if (habits !== undefined) {
    total += habits * HABIT_WEIGHT;
    weight += HABIT_WEIGHT;
  }
  return weight === 0 ? null : Math.round(total / weight);
};

export const scoreDoseOf = (score: number): number => {
  if (score >= RULES.flowFloor) return FULL_DOSE;
  if (score >= RULES.steadyFloor) return STEADY_DOSE;
  return FOUNDATION_DOSE;
};

export const startingPointOf = (
  details: DocumentData,
  historyBody: number | null = null,
): StartingPoint => {
  const body = historyBody ?? answerBodyOf(details);
  const fuel = fuelOf(details);
  const balance = balanceOf(details);
  const score = scoreOf(body, fuel, balance) ?? 0;
  const scoreDose = scoreDoseOf(score);
  const recent = textOf(recordOf(details.goalsActivity).recentTraining);
  const recentDose = RECENT_DOSE[recent] ?? FULL_DOSE;
  return {
    body,
    fuel,
    balance,
    score,
    scoreDose,
    recentDose,
    week1Dose: Math.min(scoreDose, recentDose),
    foundationBlock: score < RULES.steadyFloor,
    bodyFromHistory: historyBody !== null,
  };
};
