import {z} from "zod";
import {MAX_HABIT_NUDGE_INPUT_LENGTH} from "../constants/ai.constants";

const count = z.number().int().min(0).max(10_000);

export const habitNudgeValidator = z.object({
  kind: z.enum(["relapse", "milestone", "comeback", "protection"]),
  habit: z.string().trim().min(1).max(80),
  isQuit: z.boolean().default(false),
  streakDays: count.default(0),
  previousStreakDays: count.default(0),
  missedDays: count.default(0),
  recentSlips: count.default(0),
  draft: z.string().trim().max(MAX_HABIT_NUDGE_INPUT_LENGTH).optional(),
});

export type HabitNudgeInput = z.infer<typeof habitNudgeValidator>;
