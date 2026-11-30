import {logger} from "firebase-functions";
import {ApiError} from "../common/api.error";
import {hashKey, recordOf} from "../common/utils";
import {
  onboardingDetailsCollection,
  recipePoolCacheCollection,
} from "../constants/collections";
import {
  DIET_PLAN_SOURCE,
  DIET_PLAN_VERSION,
  PLAN_SLOTS,
  PlanSlot,
  RECIPE_POOL_MIN_SIZE,
  RECIPE_POOL_PAGES,
  RECIPE_POOL_PAGE_SIZE,
  RECIPE_POOL_TTL_MS,
  RECIPE_POOL_VERSION,
} from "../constants/diet.plan.constants";
import {
  DietPlan,
  DietPreferences,
  PoolRecipe,
  poolRecipeSchema,
} from "../models/diet.plan.model";
import {
  assembleDietPlanDays,
  dietPreferencesOf,
  preferencesKeyOf,
  slotCandidates,
  ymoveDietOf,
} from "./diet.plan.rules.helper";
import {ymoveGet} from "./ymove.helper";

interface YmoveRecipe {
  id?: string;
  title?: string;
  calories?: number | null;
  protein?: number | null;
  carbs?: number | null;
  fat?: number | null;
  imageUrl?: string | null;
  ingredients?: unknown;
}

interface YmoveRecipeList {
  data?: YmoveRecipe[];
  pagination?: {totalPages?: number};
}

const planUnavailable = () => new ApiError(
  "DIET_PLAN_UNAVAILABLE",
  "WAVE couldn't build your diet plan right now.",
);

const ingredientText = (value: unknown): string => {
  if (typeof value === "string") return value;
  if (!Array.isArray(value)) return "";
  return value
    .map((item) => typeof item === "string" ? item : recordOf(item).name)
    .filter((name): name is string => typeof name === "string")
    .join(", ");
};

const toPoolRecipe = (recipe: YmoveRecipe): PoolRecipe | null => {
  const title = recipe.title?.trim();
  if (!recipe.id || !title || !recipe.calories || recipe.calories <= 0) {
    return null;
  }
  return {
    id: recipe.id,
    title,
    calories: recipe.calories,
    proteinG: recipe.protein ?? 0,
    carbsG: recipe.carbs ?? 0,
    fatG: recipe.fat ?? 0,
    imageUrl: recipe.imageUrl ?? null,
    text: `${title}, ${ingredientText(recipe.ingredients)}`.toLowerCase(),
  };
};

const fetchPool = async (
  slot: PlanSlot,
  diet: string | null,
): Promise<PoolRecipe[]> => {
  const recipes: PoolRecipe[] = [];
  for (let page = 1; page <= RECIPE_POOL_PAGES; page++) {
    const body = await ymoveGet<YmoveRecipeList>("/recipes/search", {
      mealType: slot,
      page: `${page}`,
      pageSize: `${RECIPE_POOL_PAGE_SIZE}`,
      ...(diet ? {diet} : {}),
    }, planUnavailable);
    for (const item of body?.data ?? []) {
      const recipe = toPoolRecipe(item);
      if (recipe) recipes.push(recipe);
    }
    if (page >= (body?.pagination?.totalPages ?? 0)) break;
  }
  return recipes;
};

const poolDoc = (slot: PlanSlot, diet: string | null) =>
  recipePoolCacheCollection.doc(
    hashKey(`${RECIPE_POOL_VERSION}:${diet ?? "any"}:${slot}`));

const loadPool = async (
  slot: PlanSlot,
  diet: string | null,
): Promise<PoolRecipe[]> => {
  const doc = poolDoc(slot, diet);
  const snapshot = await doc.get();
  const cachedAt = Date.parse(snapshot.get("cachedAt") ?? "");
  if (snapshot.exists && Number.isFinite(cachedAt) &&
    Date.now() - cachedAt <= RECIPE_POOL_TTL_MS) {
    const parsed = poolRecipeSchema.array().safeParse(snapshot.get("recipes"));
    if (parsed.success) return parsed.data;
  }

  const recipes = await fetchPool(slot, diet);
  await doc.set({
    slot,
    diet,
    version: RECIPE_POOL_VERSION,
    recipes,
    cachedAt: new Date().toISOString(),
  }).catch((error) => logger.error("loadPool: cache write failed", {error}));
  return recipes;
};

export const loadDietPreferences = async (
  uid: string,
): Promise<DietPreferences> => {
  const snapshot = await onboardingDetailsCollection.doc(uid).get();
  return dietPreferencesOf(recordOf(snapshot.get("healthDiet")));
};

export const buildDietPlan = async (
  uid: string,
  startDate: string,
  targetCalories: number,
  preferences: DietPreferences,
): Promise<DietPlan> => {
  const diet = ymoveDietOf(preferences);
  const pools = {} as Record<PlanSlot, PoolRecipe[]>;
  for (const slot of PLAN_SLOTS) pools[slot] = await loadPool(slot, diet);

  const candidates = {} as Record<PlanSlot, PoolRecipe[]>;
  for (const slot of PLAN_SLOTS) {
    candidates[slot] = slotCandidates(pools, slot, targetCalories, preferences);
    if (candidates[slot].length < RECIPE_POOL_MIN_SIZE) {
      logger.warn("buildDietPlan: too few recipes", {
        slot,
        diet,
        count: candidates[slot].length,
      });
      throw planUnavailable();
    }
  }

  return {
    version: DIET_PLAN_VERSION,
    source: DIET_PLAN_SOURCE,
    startDate,
    targetCalories,
    preferencesKey: preferencesKeyOf(preferences),
    days: assembleDietPlanDays(
      candidates,
      targetCalories,
      `${uid}:${startDate}`,
    ),
    createdAt: new Date().toISOString(),
  };
};
