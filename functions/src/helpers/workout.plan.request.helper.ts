import {DocumentData} from "firebase-admin/firestore";
import {clamp, recordOf} from "../common/utils";
import {
  HOME_GYM,
  NO_EQUIPMENT,
  PLAN_KEEP,
  PlanRequest,
  PlanRequestDay,
} from "../models/workout.plan.request.model";
import {
  SECTION_KEYS,
  WEEKDAYS,
  planProfileOf,
  sessionDaysOf,
  trainingTypeOf,
} from "./workout.plan.profile.helper";

export type PlanChanges = Record<string, Record<string, unknown>>;

export const MIN_PLAN_DAYS = 2;
export const MAX_PLAN_DAYS = 7;
export const MIN_PREVIEW_DAYS = 7;
export const MAX_PREVIEW_DAYS = 90;
export const MAX_PLAN_LENGTH_DAYS = 365;
export const MAX_DAY_FOCUSES = 3;
export const MIN_SESSION_MINUTES = 10;
export const MAX_SESSION_MINUTES = 180;
export const MAX_DAY_EXERCISES = 15;
const MAX_AVOIDED = 20;
const MAX_NAME_LENGTH = 60;
const MAX_SETS = 12;
const MAX_REPS = 100;
const MAX_SECONDS = 3600;
const MAX_WEIGHT_KG = 500;
const DATE_PATTERN = /^\d{4}-\d{2}-\d{2}$/;

const SESSION_LENGTHS = [30, 45, 60, 75, 90, 105];
const FOUR_DAY_PLAN = 4;
const FULL_BODY = "Full Body";
const RECOMMENDED = "Recommended";

const WEEKDAY_NAMES = Object.keys(WEEKDAYS);

const wholeOf = (value: number): number =>
  Number.isFinite(value) ? Math.round(value) : 0;

const cleanWeekdays = (days: number[]): number[] =>
  [...new Set(days.map(wholeOf))]
    .filter((day) => day >= 1 && day <= WEEKDAY_NAMES.length)
    .sort((a, b) => a - b);

const nearestLengthOf = (minutes: number): number =>
  SESSION_LENGTHS.reduce((best, length) =>
    Math.abs(length - minutes) < Math.abs(best - minutes) ? length : best);

const limited = (value: number, max: number): number =>
  clamp(wholeOf(value), 0, max);

const minutesOf = (value: number): number => {
  const minutes = wholeOf(value);
  return minutes > 0 ?
    clamp(minutes, MIN_SESSION_MINUTES, MAX_SESSION_MINUTES) :
    0;
};

const nameOf = (value: string): string =>
  value.replace(/\s+/g, " ").trim().slice(0, MAX_NAME_LENGTH);

const cleanExercises = (day: PlanRequestDay): PlanRequestDay["exercises"] =>
  day.exercises
    .map((exercise) => ({
      name: nameOf(exercise.name),
      sets: limited(exercise.sets, MAX_SETS),
      reps: limited(exercise.reps, MAX_REPS),
      seconds: limited(exercise.seconds, MAX_SECONDS),
      weightKg: clamp(exercise.weightKg, 0, MAX_WEIGHT_KG) || 0,
    }))
    .filter((exercise) => exercise.name.length > 0)
    .slice(0, MAX_DAY_EXERCISES);

const daysOn = (request: PlanRequest, weekday: number): PlanRequestDay[] => {
  const merged = new Map<string, PlanRequestDay>();
  for (const day of request.dayFocus) {
    if (wholeOf(day.weekday) !== weekday) continue;
    const saved = merged.get(day.focus);
    const exercises = cleanExercises(day);
    merged.set(day.focus, {
      weekday,
      focus: day.focus,
      minutes: minutesOf(day.minutes) || (saved?.minutes ?? 0),
      onlyThese: exercises.length > 0 && day.onlyThese,
      exercises: [...(saved?.exercises ?? []), ...exercises],
    });
  }
  return [...merged.values()].slice(0, MAX_DAY_FOCUSES);
};

export const sanitizePlanRequest = (request: PlanRequest): PlanRequest => {
  const dayFocus = cleanWeekdays(request.dayFocus.map((day) => day.weekday))
    .flatMap((weekday) => daysOn(request, weekday));
  const weekdays = dayFocus.length > 0 ?
    cleanWeekdays(dayFocus.map((day) => day.weekday)) :
    cleanWeekdays(request.weekdays);
  const preview = wholeOf(request.previewDays);
  return {
    weekdays,
    dayFocus,
    daysPerWeek: weekdays.length > 0 ?
      weekdays.length :
      limited(request.daysPerWeek, WEEKDAY_NAMES.length),
    sessionMinutes: minutesOf(request.sessionMinutes),
    equipment: request.equipment,
    split: request.split,
    trainingType: request.trainingType,
    level: request.level,
    goal: request.goal,
    avoid: request.avoid
      .map(nameOf)
      .filter((name) => name.length > 0)
      .slice(0, MAX_AVOIDED),
    exercisesPerDay: limited(request.exercisesPerDay, MAX_DAY_EXERCISES),
    sets: limited(request.sets, MAX_SETS),
    reps: limited(request.reps, MAX_REPS),
    startDate: DATE_PATTERN.test(request.startDate.trim()) ?
      request.startDate.trim() :
      "",
    planDays: limited(request.planDays, MAX_PLAN_LENGTH_DAYS),
    previewDays: preview > 0 ?
      clamp(preview, MIN_PREVIEW_DAYS, MAX_PREVIEW_DAYS) :
      0,
  };
};

const lengthLabelOf = (minutes: number): string =>
  minutes === SESSION_LENGTHS[SESSION_LENGTHS.length - 1] ?
    `${minutes}+ min` :
    `${minutes} min`;

const requestedDaysOf = (
  details: DocumentData,
  request: PlanRequest,
): number[] => {
  if (request.weekdays.length >= MIN_PLAN_DAYS) return request.weekdays;
  if (request.weekdays.length > 0) {
    return sessionDaysOf(request.weekdays, MIN_PLAN_DAYS);
  }
  if (request.daysPerWeek === 0) return [];
  const count = clamp(request.daysPerWeek, MIN_PLAN_DAYS, MAX_PLAN_DAYS);
  return sessionDaysOf(planProfileOf(details).weekdays, count);
};

export const planChangesOf = (
  details: DocumentData,
  raw: PlanRequest,
): PlanChanges => {
  const request = sanitizePlanRequest(raw);
  const type = trainingTypeOf(details);
  const section: Record<string, unknown> = {};
  const setup: Record<string, unknown> = {};

  const days = requestedDaysOf(details, request);
  if (days.length > 0) {
    const names = days.map((day) => WEEKDAY_NAMES[day - 1]);
    section[type === "Yoga" ? "practiceDays" : "trainingDays"] = names;
    setup.trainingDays = names;
    setup.optionalDays = [];
  }
  if (request.sessionMinutes > 0) {
    const minutes = nearestLengthOf(request.sessionMinutes);
    section[type === "Yoga" ? "practiceDuration" : "workoutDuration"] =
      lengthLabelOf(minutes);
    setup.sessionMinutes = minutes;
  }
  if (recordOf(details.trainingSetup).coachLed === true) {
    setup.coachLed = false;
  }
  if (type === "Gym") {
    const saved = recordOf(details[SECTION_KEYS[type]]).preferredSplit;
    if (request.equipment !== PLAN_KEEP) {
      section.equipment = request.equipment === NO_EQUIPMENT ?
        HOME_GYM :
        request.equipment;
    }
    if (request.split !== PLAN_KEEP) {
      section.preferredSplit = request.split;
    } else if (days.length >= FOUR_DAY_PLAN && saved === FULL_BODY) {
      section.preferredSplit = RECOMMENDED;
    }
  }

  return {
    ...(Object.keys(section).length > 0 ? {[SECTION_KEYS[type]]: section} : {}),
    ...(Object.keys(setup).length > 0 ? {trainingSetup: setup} : {}),
  };
};

export const withPlanChanges = (
  details: DocumentData,
  changes: PlanChanges,
): DocumentData => ({
  ...details,
  ...Object.fromEntries(Object.entries(changes).map(([key, value]) =>
    [key, {...recordOf(details[key]), ...value}])),
});
