import {
  GYM_PROGRAMS,
  GymProgramDaySpec,
  GymProgramSpec,
} from "./gym.generated";

export {GYM_PROGRAMS} from "./gym.generated";
export type {GymMoveSpec, GymProgramDaySpec, GymProgramSpec} from
  "./gym.generated";

export const GYM_COURSE_PREFIX = "gym-";
export const GYM_EXERCISE_PREFIX = "GX-";
export const GYM_LEVEL_CODES = ["UB", "BG", "BI", "IA", "AD"] as const;
export type GymLevelCode = typeof GYM_LEVEL_CODES[number];

export const GYM_LEVEL_NAMES: Record<GymLevelCode, string> = {
  UB: "Ultra Beginner",
  BG: "Beginner",
  BI: "Beginner → Intermediate",
  IA: "Intermediate → Advanced",
  AD: "Advanced",
};

export const GYM_EXPERIENCE: Record<GymLevelCode, string> = {
  UB: "Beginner",
  BG: "Beginner",
  BI: "Intermediate",
  IA: "Advanced",
  AD: "Advanced",
};

export const GYM_LEGACY_LEVELS: Record<string, GymLevelCode> = {
  Beginner: "BG",
  Intermediate: "BI",
  Advanced: "IA",
};

const THREE_DAY: Record<GymLevelCode, string> = {
  UB: "GUB-01",
  BG: "GBG-01",
  BI: "GBI-01",
  IA: "GIA-01",
  AD: "GAD-01",
};

const FOUR_DAY: Record<GymLevelCode, string> = {
  UB: "GUB-01",
  BG: "GBG-02",
  BI: "GBI-02",
  IA: "GIA-02",
  AD: "GAD-02",
};

export const gymLevelOf = (value: string): GymLevelCode | null =>
  (GYM_LEVEL_CODES as readonly string[]).includes(value) ?
    value as GymLevelCode :
    null;

export const usesFourDays = (days: number, split: string): boolean => {
  if (split === "Full Body") return false;
  if (split === "Upper Lower" || split === "Bro Split") return true;
  return days >= 4;
};

export const gymProgramIdFor = (
  level: GymLevelCode,
  days: number,
  split: string,
): string => (usesFourDays(days, split) ? FOUR_DAY : THREE_DAY)[level];

export const gymProgramOf = (id: string): GymProgramSpec | undefined =>
  GYM_PROGRAMS.find((program) => program.id === id);

export const gymCourseOf = (id: string): string =>
  `${GYM_COURSE_PREFIX}${id.toLowerCase()}`;

export const gymTrainingDaysOf = (
  program: GymProgramSpec,
): GymProgramDaySpec[] => program.days.filter((day) => !day.optional);
