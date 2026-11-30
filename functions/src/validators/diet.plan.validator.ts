import {z} from "zod";
import {
  DIET_PLAN_MAX_CALORIES,
  DIET_PLAN_MIN_CALORIES,
} from "../constants/diet.plan.constants";

export const dietPlanValidator = z.object({
  startDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  calories: z.number().int()
    .min(DIET_PLAN_MIN_CALORIES)
    .max(DIET_PLAN_MAX_CALORIES),
});

export type DietPlanRequest = z.infer<typeof dietPlanValidator>;
