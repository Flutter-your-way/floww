import {logger} from "firebase-functions";
import {defineString} from "firebase-functions/params";
import {YMOVE_FOOD_PROVIDER} from "../constants/ymove.constants";
import {CatalogFood} from "../models/food.model";
import {USDA_PROVIDER, searchUsdaFoods} from "./usda.helper";
import {searchYmoveFoods} from "./ymove.food.helper";

type FoodSearchProvider = (query: string) => Promise<CatalogFood[]>;

export interface ProviderFoods {
  foods: CatalogFood[];
  provider: string;
}

const FOOD_PROVIDERS: Record<string, FoodSearchProvider> = {
  [YMOVE_FOOD_PROVIDER]: searchYmoveFoods,
  [USDA_PROVIDER]: searchUsdaFoods,
};

const FALLBACK_PROVIDER = USDA_PROVIDER;

const foodDataProvider = defineString("FOOD_DATA_PROVIDER", {
  default: YMOVE_FOOD_PROVIDER,
});

export const activeFoodProvider = (): string => {
  const name = foodDataProvider.value().trim().toLowerCase();
  if (FOOD_PROVIDERS[name]) return name;
  logger.warn("activeFoodProvider: unknown provider, using default", {name});
  return YMOVE_FOOD_PROVIDER;
};

export const searchProviderFoods = async (
  query: string,
): Promise<ProviderFoods> => {
  const provider = activeFoodProvider();
  try {
    return {foods: await FOOD_PROVIDERS[provider](query), provider};
  } catch (error) {
    if (provider === FALLBACK_PROVIDER) throw error;
    logger.warn("searchProviderFoods: falling back", {provider, error});
    return {
      foods: await FOOD_PROVIDERS[FALLBACK_PROVIDER](query),
      provider: FALLBACK_PROVIDER,
    };
  }
};
