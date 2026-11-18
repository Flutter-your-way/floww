import {
  CALISTHENICS_PROGRAMS,
  CalProgramDaySpec,
  CalProgramSpec,
} from "./calisthenics.generated";

export {CALISTHENICS_PROGRAMS} from "./calisthenics.generated";
export type {
  CalMoveSpec,
  CalProgramDaySpec,
  CalProgramSpec,
} from "./calisthenics.generated";

export const CALISTHENICS_COURSE_PREFIX = "calisthenics-";

export const CALISTHENICS_LEVEL_NAMES: Record<number, string> = {
  1: "Ultra Beginner",
  2: "Beginner",
  3: "Beginner → Intermediate",
  4: "Intermediate → Advanced",
  5: "Advanced",
};

export const CALISTHENICS_START_PROGRAMS: Record<number, string> = {
  1: "UB-01",
  2: "BG-01",
  3: "BI-01",
  4: "IA-01",
  5: "AD-01",
};

export const CALISTHENICS_LEGACY_LEVELS: Record<number, number> = {
  1: 1,
  2: 3,
  3: 4,
  4: 5,
};

export const CALISTHENICS_LEVEL_COUNT = 5;
export const CALISTHENICS_RESERVE = 2;

export const CALISTHENICS_EXPERIENCE: Record<number, string> = {
  1: "Beginner",
  2: "Beginner",
  3: "Intermediate",
  4: "Advanced",
  5: "Advanced",
};

export const calisthenicsProgramOf = (
  id: string,
): CalProgramSpec | undefined =>
  CALISTHENICS_PROGRAMS.find((program) => program.id === id);

export const calisthenicsCourseOf = (id: string): string =>
  `${CALISTHENICS_COURSE_PREFIX}${id.toLowerCase()}`;

export const calisthenicsTrainingDaysOf = (
  program: CalProgramSpec,
): CalProgramDaySpec[] => program.days.filter((day) => !day.optional);
