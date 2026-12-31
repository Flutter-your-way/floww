import {z} from "zod";

export const PLAN_KEEP = "keep";
export const HOME_GYM = "Home Gym";
export const NO_EQUIPMENT = "None";

export const PLAN_FOCUSES = [
  "Full Body",
  "Upper Body",
  "Lower Body",
  "Push",
  "Pull",
  "Legs",
  "Chest",
  "Back",
  "Shoulders",
  "Arms",
  "Biceps",
  "Triceps",
  "Forearms",
  "Quads",
  "Hamstrings",
  "Glutes",
  "Calves",
  "Core",
  "Cardio",
  "Mobility",
  "Yoga",
  "Calisthenics",
] as const;

export const planExerciseSchema = z.object({
  name: z.string(),
  sets: z.number(),
  reps: z.number(),
  seconds: z.number(),
  weightKg: z.number(),
});

export const planDaySchema = z.object({
  weekday: z.number(),
  focus: z.enum(PLAN_FOCUSES),
  minutes: z.number(),
  onlyThese: z.boolean(),
  exercises: z.array(planExerciseSchema),
});

export const planRequestSchema = z.object({
  weekdays: z.array(z.number()),
  daysPerWeek: z.number(),
  dayFocus: z.array(planDaySchema),
  sessionMinutes: z.number(),
  equipment: z.enum([
    PLAN_KEEP,
    "Full Gym",
    "Basic Gym",
    HOME_GYM,
    NO_EQUIPMENT,
  ]),
  split: z.enum([
    PLAN_KEEP,
    "Recommended",
    "Full Body",
    "Upper Lower",
    "Push Pull Legs",
    "Bro Split",
  ]),
  trainingType: z.enum([PLAN_KEEP, "Gym", "Calisthenics", "Yoga"]),
  level: z.enum([PLAN_KEEP, "Beginner", "Intermediate", "Advanced"]),
  goal: z.enum([PLAN_KEEP, "Strength", "Muscle", "Fat Loss", "Endurance"]),
  avoid: z.array(z.string()),
  exercisesPerDay: z.number(),
  sets: z.number(),
  reps: z.number(),
  startDate: z.string(),
  planDays: z.number(),
  previewDays: z.number(),
});

export type PlanRequest = z.infer<typeof planRequestSchema>;
export type PlanRequestDay = z.infer<typeof planDaySchema>;

export const EMPTY_PLAN_REQUEST: PlanRequest = {
  weekdays: [],
  daysPerWeek: 0,
  dayFocus: [],
  sessionMinutes: 0,
  equipment: PLAN_KEEP,
  split: PLAN_KEEP,
  trainingType: PLAN_KEEP,
  level: PLAN_KEEP,
  goal: PLAN_KEEP,
  avoid: [],
  exercisesPerDay: 0,
  sets: 0,
  reps: 0,
  startDate: "",
  planDays: 0,
  previewDays: 0,
};

export const planRequestInput = planRequestSchema.partial().extend({
  dayFocus: z.array(
    planDaySchema.partial({minutes: true, onlyThese: true, exercises: true}),
  ).optional(),
}).transform((input): PlanRequest => ({
  ...EMPTY_PLAN_REQUEST,
  ...input,
  dayFocus: (input.dayFocus ?? []).map((day) => ({
    ...day,
    minutes: day.minutes ?? 0,
    onlyThese: day.onlyThese ?? false,
    exercises: day.exercises ?? [],
  })),
}));
