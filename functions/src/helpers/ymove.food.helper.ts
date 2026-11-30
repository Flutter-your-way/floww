import {logger} from "firebase-functions";
import {ApiError} from "../common/api.error";
import {toAmount} from "../common/utils";
import {FOOD_SEARCH_RESULT_LIMIT} from "../constants/usda.constants";
import {
  YMOVE_FOOD_PAGE_SIZE,
  YMOVE_FOOD_PROVIDER,
  YMOVE_SHORT_SERVING_LENGTH,
  YMOVE_USDA_SOURCE,
} from "../constants/ymove.constants";
import {CatalogFood, FoodNutrition} from "../models/food.model";
import {fetchUsdaNutritionPer100g} from "./usda.helper";
import {ymoveGet} from "./ymove.helper";

interface YmoveFood {
  id?: string;
  fdcId?: number | null;
  name?: string;
  displayName?: string | null;
  servingSize?: number | null;
  servingDescription?: string | null;
  calories?: number | null;
  protein?: number | null;
  carbs?: number | null;
  fat?: number | null;
  fiber?: number | null;
  sugar?: number | null;
  sodium?: number | null;
  source?: string | null;
}

interface YmoveFoodList {
  data?: YmoveFood[];
}

interface YmoveCandidate {
  food: CatalogFood;
  fdcId: number | null;
}

const PER_100G = 100;
const MICRO_DIGITS = 2;
const GRAMS_SERVING = /\(\s*\d+(\.\d+)?\s*g\s*\)$/i;

const searchUnavailable = () => new ApiError(
  "SEARCH_UNAVAILABLE",
  "Food search is unavailable right now.",
);

const servingOf = (description: string | null | undefined, grams: number) => {
  const text = description?.trim() ?? "";
  if (text.length <= YMOVE_SHORT_SERVING_LENGTH && GRAMS_SERVING.test(text)) {
    return text;
  }
  return `${toAmount(grams, 0)} g`;
};

const scaleGroup = <T extends Record<string, number>>(
  values: T,
  factor: number,
): T => {
  const scaled = {} as Record<string, number>;
  for (const [key, value] of Object.entries(values)) {
    scaled[key] = toAmount(value * factor, MICRO_DIGITS);
  }
  return scaled as T;
};

const servingNutrition = (
  per100g: FoodNutrition,
  food: CatalogFood,
): FoodNutrition => {
  const factor = food.weightG / PER_100G;
  const macros = scaleGroup(per100g.macros, factor);
  return {
    macros: {
      ...macros,
      calories: food.calories,
      proteinG: food.proteinG,
      carbsG: food.carbsG,
      fatG: food.fatG,
      fiberG: food.fiberG,
      sugarG: food.sugarG,
    },
    vitamins: scaleGroup(per100g.vitamins, factor),
    minerals: {
      ...scaleGroup(per100g.minerals, factor),
      sodiumMg: food.sodiumMg,
    },
  };
};

const toCandidate = (item: YmoveFood): YmoveCandidate | null => {
  const name = (item.displayName ?? item.name ?? "").trim();
  const grams = item.servingSize ?? 0;
  if (!item.id || !name || typeof item.calories !== "number" || grams <= 0) {
    return null;
  }

  const food: CatalogFood = {
    id: `${YMOVE_FOOD_PROVIDER}_${item.id}`,
    name,
    serving: servingOf(item.servingDescription, grams),
    weightG: toAmount(grams),
    calories: toAmount(item.calories, 0),
    proteinG: toAmount(item.protein ?? 0),
    carbsG: toAmount(item.carbs ?? 0),
    fatG: toAmount(item.fat ?? 0),
    fiberG: toAmount(item.fiber ?? 0),
    sugarG: toAmount(item.sugar ?? 0),
    sodiumMg: toAmount(item.sodium ?? 0),
    waterMl: 0,
    source: YMOVE_FOOD_PROVIDER,
  };
  const fdcId = item.source === YMOVE_USDA_SOURCE && item.fdcId ?
    item.fdcId : null;
  return {food, fdcId};
};

const withUsdaNutrition = async (
  candidates: YmoveCandidate[],
): Promise<CatalogFood[]> => {
  const fdcIds = candidates
    .map((candidate) => candidate.fdcId)
    .filter((id): id is number => id !== null);

  let per100g = new Map<number, FoodNutrition>();
  try {
    per100g = await fetchUsdaNutritionPer100g(fdcIds);
  } catch (error) {
    logger.warn("withUsdaNutrition: micronutrients skipped", {error});
  }

  return candidates.map(({food, fdcId}) => {
    const values = fdcId === null ? undefined : per100g.get(fdcId);
    if (!values) return food;
    const nutrition = servingNutrition(values, food);
    return {...food, waterMl: nutrition.macros.waterMl, nutrition};
  });
};

export const searchYmoveFoods = async (
  query: string,
): Promise<CatalogFood[]> => {
  const body = await ymoveGet<YmoveFoodList>(
    "/foods",
    {query, pageSize: `${YMOVE_FOOD_PAGE_SIZE}`},
    searchUnavailable,
  );

  const seen = new Set<string>();
  const candidates: YmoveCandidate[] = [];
  for (const item of body?.data ?? []) {
    const candidate = toCandidate(item);
    const key = candidate?.food.name.toLowerCase();
    if (!candidate || !key || seen.has(key)) continue;
    seen.add(key);
    candidates.push(candidate);
    if (candidates.length >= FOOD_SEARCH_RESULT_LIMIT) break;
  }
  return withUsdaNutrition(candidates);
};
