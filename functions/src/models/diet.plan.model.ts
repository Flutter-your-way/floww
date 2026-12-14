import {z} from "zod";
import {PLAN_SLOTS} from "../constants/diet.plan.constants";

export const poolRecipeSchema = z.object({
  id: z.string(),
  title: z.string(),
  calories: z.number(),
  proteinG: z.number(),
  carbsG: z.number(),
  fatG: z.number(),
  imageUrl: z.string().nullable(),
  text: z.string(),
});

export const dietPlanMealSchema = z.object({
  mealType: z.enum(PLAN_SLOTS),
  name: z.string(),
  recipeId: z.string(),
  imageUrl: z.string().nullable(),
  servings: z.number(),
  calories: z.number(),
  proteinG: z.number(),
  carbsG: z.number(),
  fatG: z.number(),
});

export const dietPlanDaySchema = z.object({
  dayNumber: z.number(),
  meals: z.array(dietPlanMealSchema),
});

export const dietPlanSchema = z.object({
  version: z.string(),
  source: z.string(),
  startDate: z.string(),
  targetCalories: z.number(),
  preferencesKey: z.string(),
  days: z.array(dietPlanDaySchema),
  createdAt: z.string(),
});

export type PoolRecipe = z.infer<typeof poolRecipeSchema>;
export type DietPlanMeal = z.infer<typeof dietPlanMealSchema>;
export type DietPlanDay = z.infer<typeof dietPlanDaySchema>;
export type DietPlan = z.infer<typeof dietPlanSchema>;

export interface DietPreferences {
  diet: string;
  allergies: string[];
  restrictions: string[];
  otherAllergies?: string[];
}
