import {logger} from "firebase-functions";
import {ApiError} from "../common/api.error";
import {toAmount} from "../common/utils";
import {usdaApiKey} from "../constants/secrets";
import {
  FOOD_SEARCH_RESULT_LIMIT,
  USDA_ABRIDGED_FORMAT,
  USDA_NUTRIENT_NUMBERS,
  USDA_DATA_TYPES,
  USDA_FOODS_URL,
  USDA_MAX_BATCH_IDS,
  USDA_MAX_NUTRIENT_FILTER,
  USDA_MINERAL_IDS,
  USDA_NUTRIENT_IDS,
  USDA_PAGE_SIZE,
  USDA_VITAMIN_IDS,
  USDA_SEARCH_URL,
  USDA_SERVING,
  USDA_SERVING_WEIGHT_G,
  USDA_TIMEOUT_MS,
} from "../constants/usda.constants";
import {CatalogFood, FoodNutrition} from "../models/food.model";

interface UsdaNutrient {
  nutrientId?: number;
  unitName?: string;
  value?: number;
}

interface UsdaDetailNutrient {
  number?: string;
  unitName?: string;
  amount?: number;
}

interface UsdaFood {
  fdcId?: number;
  description?: string;
  foodNutrients?: UsdaNutrient[];
}

interface UsdaDetailFood {
  fdcId?: number;
  foodNutrients?: UsdaDetailNutrient[];
}

interface UsdaSearchResponse {
  foods?: UsdaFood[];
}

const NUTRIENT_ID_OF_NUMBER = new Map(
  Object.entries(USDA_NUTRIENT_NUMBERS)
    .map(([id, number]) => [number, Number(id)]),
);

const KCAL_UNIT = "KCAL";
const MICRO_DIGITS = 2;
export const USDA_PROVIDER = "usda";

const nutrientValue = (
  nutrients: UsdaNutrient[],
  ids: readonly number[],
  unit?: string,
): number | null => {
  for (const id of ids) {
    const match = nutrients.find((nutrient) =>
      nutrient.nutrientId === id &&
      typeof nutrient.value === "number" &&
      (!unit || nutrient.unitName?.toUpperCase() === unit));
    if (match?.value !== undefined) return match.value;
  }
  return null;
};

const nutritionOf = (nutrients: UsdaNutrient[]): FoodNutrition | null => {
  const calories =
    nutrientValue(nutrients, USDA_NUTRIENT_IDS.energyKcal, KCAL_UNIT);
  if (calories === null) return null;

  const amountOf = (ids: readonly number[]) =>
    toAmount(nutrientValue(nutrients, ids) ?? 0, MICRO_DIGITS);

  const amountsOf = <K extends string>(
    ids: Record<K, readonly number[]>,
  ): Record<K, number> => {
    const values = {} as Record<K, number>;
    for (const key of Object.keys(ids) as K[]) values[key] = amountOf(ids[key]);
    return values;
  };

  return {
    macros: {
      calories: toAmount(calories, 0),
      proteinG: amountOf(USDA_NUTRIENT_IDS.proteinG),
      carbsG: amountOf(USDA_NUTRIENT_IDS.carbsG),
      fatG: amountOf(USDA_NUTRIENT_IDS.fatG),
      fiberG: amountOf(USDA_NUTRIENT_IDS.fiberG),
      sugarG: amountOf(USDA_NUTRIENT_IDS.sugarG),
      addedSugarG: amountOf(USDA_NUTRIENT_IDS.addedSugarG),
      saturatedFatG: amountOf(USDA_NUTRIENT_IDS.saturatedFatG),
      transFatG: amountOf(USDA_NUTRIENT_IDS.transFatG),
      monounsaturatedFatG: amountOf(USDA_NUTRIENT_IDS.monounsaturatedFatG),
      polyunsaturatedFatG: amountOf(USDA_NUTRIENT_IDS.polyunsaturatedFatG),
      cholesterolMg: amountOf(USDA_NUTRIENT_IDS.cholesterolMg),
      waterMl: amountOf(USDA_NUTRIENT_IDS.waterG),
    },
    vitamins: amountsOf(USDA_VITAMIN_IDS),
    minerals: amountsOf(USDA_MINERAL_IDS),
  };
};

const toCatalogFood = (food: UsdaFood): CatalogFood | null => {
  const name = food.description?.trim();
  if (!food.fdcId || !name) return null;

  const nutrition = nutritionOf(food.foodNutrients ?? []);
  if (!nutrition) return null;
  const {macros, minerals} = nutrition;

  return {
    id: `usda_${food.fdcId}`,
    name,
    serving: USDA_SERVING,
    weightG: USDA_SERVING_WEIGHT_G,
    calories: macros.calories,
    proteinG: macros.proteinG,
    carbsG: macros.carbsG,
    fatG: macros.fatG,
    fiberG: macros.fiberG,
    sugarG: macros.sugarG,
    sodiumMg: minerals.sodiumMg,
    waterMl: macros.waterMl,
    source: USDA_PROVIDER,
    nutrition,
  };
};

const usdaUnavailable = () => new ApiError(
  "SEARCH_UNAVAILABLE",
  "Food search is unavailable right now.",
);

const usdaPost = async <T>(endpoint: string, body: unknown): Promise<T> => {
  const url = new URL(endpoint);
  url.searchParams.set("api_key", usdaApiKey.value());

  let response: Response;
  try {
    response = await fetch(url, {
      method: "POST",
      headers: {"Content-Type": "application/json"},
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(USDA_TIMEOUT_MS),
    });
  } catch (error) {
    logger.error("usdaPost: request failed", {endpoint, error});
    throw usdaUnavailable();
  }

  if (!response.ok) {
    logger.error("usdaPost: bad response", {endpoint, status: response.status});
    throw usdaUnavailable();
  }
  return await response.json() as T;
};

export const searchUsdaFoods = async (
  query: string,
): Promise<CatalogFood[]> => {
  const body = await usdaPost<UsdaSearchResponse>(USDA_SEARCH_URL, {
    query,
    dataType: USDA_DATA_TYPES,
    pageSize: USDA_PAGE_SIZE,
    requireAllWords: true,
  });

  const seen = new Set<string>();
  const foods: CatalogFood[] = [];
  for (const item of body.foods ?? []) {
    const food = toCatalogFood(item);
    const key = food?.name.toLowerCase();
    if (!food || !key || seen.has(key)) continue;
    seen.add(key);
    foods.push(food);
    if (foods.length >= FOOD_SEARCH_RESULT_LIMIT) break;
  }
  return foods;
};

export const fetchUsdaNutritionPer100g = async (
  fdcIds: number[],
): Promise<Map<number, FoodNutrition>> => {
  const ids = [...new Set(fdcIds)].slice(0, USDA_MAX_BATCH_IDS);
  const nutrition = new Map<number, FoodNutrition>();
  if (ids.length === 0) return nutrition;

  const numbers = Object.values(USDA_NUTRIENT_NUMBERS);
  const chunks: number[][] = [];
  for (let index = 0; index < numbers.length;
    index += USDA_MAX_NUTRIENT_FILTER) {
    chunks.push(numbers.slice(index, index + USDA_MAX_NUTRIENT_FILTER));
  }
  const responses = await Promise.all(chunks.map((chunk) =>
    usdaPost<UsdaDetailFood[]>(USDA_FOODS_URL, {
      fdcIds: ids,
      format: USDA_ABRIDGED_FORMAT,
      nutrients: chunk,
    })));

  const nutrientsById = new Map<number, UsdaNutrient[]>();
  for (const food of responses.flatMap((foods) =>
    Array.isArray(foods) ? foods : [])) {
    if (!food.fdcId) continue;
    const list = nutrientsById.get(food.fdcId) ?? [];
    for (const item of food.foodNutrients ?? []) {
      list.push({
        nutrientId: NUTRIENT_ID_OF_NUMBER.get(Number(item.number)),
        unitName: item.unitName,
        value: item.amount,
      });
    }
    nutrientsById.set(food.fdcId, list);
  }

  for (const [fdcId, nutrients] of nutrientsById) {
    const values = nutritionOf(nutrients);
    if (values) nutrition.set(fdcId, values);
  }
  return nutrition;
};
