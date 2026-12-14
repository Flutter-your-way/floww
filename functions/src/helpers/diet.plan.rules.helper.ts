import {createHash} from "crypto";
import {
  ALCOHOL_WORDS,
  DAIRY_SAFE_PHRASES,
  DAIRY_WORDS,
  DIET_PLAN_LENGTH_DAYS,
  EGG_SAFE_PHRASES,
  EGG_WORDS,
  GLUTEN_SAFE_PHRASES,
  GLUTEN_WORDS,
  HONEY_WORDS,
  JAIN_WORDS,
  MEAT_PARTS,
  MEAT_WORDS,
  NOT_A_MEAL_WORDS,
  NUT_WORDS,
  PLAN_SLOTS,
  PORK_WORDS,
  PORTION_MAX,
  PORTION_MIN,
  PORTION_STEP,
  PlanSlot,
  SEAFOOD_PARTS,
  SEAFOOD_WORDS,
  SHELLFISH_WORDS,
  SLOT_CALORIE_SHARE,
  SLOT_SOURCES,
  SOY_WORDS,
  YMOVE_DIET_OF,
} from "../constants/diet.plan.constants";
import {
  DietPlanDay,
  DietPlanMeal,
  DietPreferences,
  PoolRecipe,
} from "../models/diet.plan.model";

interface ExclusionRule {
  words: readonly string[];
  safe?: readonly string[];
  parts?: readonly string[];
}

type RecipePools = Record<PlanSlot, PoolRecipe[]>;

const MEAT: ExclusionRule = {words: MEAT_WORDS, parts: MEAT_PARTS};
const SEAFOOD: ExclusionRule = {words: SEAFOOD_WORDS, parts: SEAFOOD_PARTS};
const EGG: ExclusionRule = {words: EGG_WORDS, safe: EGG_SAFE_PHRASES};
const DAIRY: ExclusionRule = {words: DAIRY_WORDS, safe: DAIRY_SAFE_PHRASES};
const HONEY: ExclusionRule = {words: HONEY_WORDS};
const NUTS: ExclusionRule = {words: NUT_WORDS};
const GLUTEN: ExclusionRule = {words: GLUTEN_WORDS, safe: GLUTEN_SAFE_PHRASES};
const SOY: ExclusionRule = {words: SOY_WORDS};
const PORK: ExclusionRule = {words: PORK_WORDS};
const ALCOHOL: ExclusionRule = {words: ALCOHOL_WORDS};
const SHELLFISH: ExclusionRule = {words: SHELLFISH_WORDS};
const JAIN_ROOTS: ExclusionRule = {words: JAIN_WORDS};

const DIET_RULES: Record<string, ExclusionRule[]> = {
  vegan: [MEAT, SEAFOOD, EGG, DAIRY, HONEY],
  vegetarian: [MEAT, SEAFOOD, EGG],
  eggetarian: [MEAT, SEAFOOD],
};

const ALLERGY_RULES: Record<string, ExclusionRule[]> = {
  nuts: [NUTS],
  dairy: [DAIRY],
  gluten: [GLUTEN],
  eggs: [EGG],
  seafood: [SEAFOOD],
  soy: [SOY],
};

const RESTRICTION_RULES: Record<string, ExclusionRule[]> = {
  "halal": [PORK, ALCOHOL],
  "kosher": [PORK, SHELLFISH],
  "jain": [MEAT, SEAFOOD, EGG, HONEY, ALCOHOL, JAIN_ROOTS],
  "lactose free": [DAIRY],
  "gluten free": [GLUTEN],
};

const KOSHER = "kosher";
const JAIN = "jain";

const escape = (word: string) => word.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

const patternOf = (words: readonly string[]) => new RegExp(
  `\\b(${words.map(escape).join("|")})(s|es)?\\b`,
  "i",
);

const patternCache = new WeakMap<readonly string[], RegExp>();
const cachedPattern = (words: readonly string[]): RegExp => {
  let pattern = patternCache.get(words);
  if (!pattern) {
    pattern = patternOf(words);
    patternCache.set(words, pattern);
  }
  return pattern;
};

const matchesRule = (text: string, rule: ExclusionRule): boolean => {
  let haystack = text;
  for (const phrase of rule.safe ?? []) {
    haystack = haystack.split(phrase).join(" ");
  }
  if ((rule.parts ?? []).some((part) => haystack.includes(part))) return true;
  return cachedPattern(rule.words).test(haystack);
};

const NOT_A_MEAL = new RegExp(
  `\\b(${NOT_A_MEAL_WORDS.map(escape).join("|")})s?\\s*(\\(.*\\))?$`,
  "i",
);

const normalized = (value: unknown): string =>
  typeof value === "string" ? value.trim().toLowerCase() : "";

const normalizedList = (value: unknown): string[] =>
  (Array.isArray(value) ? value : [])
    .map(normalized)
    .filter((item) => item && item !== "none" && item !== "other")
    .sort();

const MIN_ALLERGEN_LENGTH = 3;

export const otherAllergiesOf = (value: unknown): string[] =>
  [...new Set(
    normalized(value)
      .split(/,|;|\band\b|\//)
      .map((item) => item.trim())
      .filter((item) => item.length >= MIN_ALLERGEN_LENGTH),
  )].sort();

const DIET_PERMISSIVENESS = ["eggetarian", "vegetarian", "vegan"];

const dietOf = (value: unknown): string => {
  const items = (Array.isArray(value) ?
    value.map(normalized) :
    normalized(value).split(",").map((item) => item.trim()))
    .filter((item) => item);
  if (items.length <= 1) return items[0] ?? "";
  if (items.some((item) => !DIET_RULES[item])) return "";
  return DIET_PERMISSIVENESS.find((diet) => items.includes(diet)) ?? "";
};

export const dietPreferencesOf = (
  healthDiet: Record<string, unknown>,
): DietPreferences => ({
  diet: dietOf(healthDiet.preferredDiet),
  allergies: normalizedList(healthDiet.foodAllergies),
  restrictions: normalizedList(healthDiet.dietaryRestrictions),
  otherAllergies: otherAllergiesOf(healthDiet.foodAllergiesOther),
});

export const preferencesKeyOf = (preferences: DietPreferences): string =>
  JSON.stringify(preferences);

export const ymoveDietOf = (preferences: DietPreferences): string | null => {
  if (preferences.restrictions.includes(JAIN)) return YMOVE_DIET_OF.jain;
  return YMOVE_DIET_OF[preferences.diet] ?? null;
};

const rulesOf = (preferences: DietPreferences): ExclusionRule[] => [
  ...(DIET_RULES[preferences.diet] ?? []),
  ...preferences.allergies.flatMap((item) => ALLERGY_RULES[item] ?? []),
  ...preferences.restrictions.flatMap((item) => RESTRICTION_RULES[item] ?? []),
  ...((preferences.otherAllergies ?? []).length > 0 ?
    [{words: preferences.otherAllergies ?? []}] :
    []),
];

export const recipeAllowed = (
  recipe: PoolRecipe,
  preferences: DietPreferences,
): boolean => {
  if (NOT_A_MEAL.test(recipe.title.trim())) return false;
  const rules = rulesOf(preferences);
  if (rules.some((rule) => matchesRule(recipe.text, rule))) return false;
  if (preferences.restrictions.includes(KOSHER) &&
    matchesRule(recipe.text, MEAT) && matchesRule(recipe.text, DAIRY)) {
    return false;
  }
  return true;
};

const seededRandom = (seed: string): () => number => {
  let state = parseInt(
    createHash("sha256").update(seed).digest("hex").slice(0, 8),
    16,
  );
  return () => {
    state = (state + 0x6d2b79f5) | 0;
    let value = Math.imul(state ^ (state >>> 15), 1 | state);
    value ^= value + Math.imul(value ^ (value >>> 7), 61 | value);
    return ((value ^ (value >>> 14)) >>> 0) / 4294967296;
  };
};

const shuffled = <T>(items: T[], random: () => number): T[] => {
  const copy = [...items];
  for (let index = copy.length - 1; index > 0; index--) {
    const swap = Math.floor(random() * (index + 1));
    [copy[index], copy[swap]] = [copy[swap], copy[index]];
  }
  return copy;
};

const portionOf = (target: number, calories: number): number => {
  const raw = Math.round(target / calories / PORTION_STEP) * PORTION_STEP;
  return Math.min(Math.max(raw, PORTION_MIN), PORTION_MAX);
};

export const slotCandidates = (
  pools: RecipePools,
  slot: PlanSlot,
  targetCalories: number,
  preferences: DietPreferences,
): PoolRecipe[] => {
  const target = targetCalories * SLOT_CALORIE_SHARE[slot];
  const seen = new Set<string>();
  const candidates: PoolRecipe[] = [];
  for (const source of SLOT_SOURCES[slot]) {
    for (const recipe of pools[source]) {
      if (seen.has(recipe.id)) continue;
      seen.add(recipe.id);
      if (recipe.calories < target * PORTION_MIN ||
        recipe.calories > target * PORTION_MAX) continue;
      if (recipeAllowed(recipe, preferences)) candidates.push(recipe);
    }
  }
  return candidates;
};

const mealOf = (
  recipe: PoolRecipe,
  slot: PlanSlot,
  target: number,
): DietPlanMeal => {
  const servings = portionOf(target, recipe.calories);
  return {
    mealType: slot,
    name: recipe.title,
    recipeId: recipe.id,
    imageUrl: recipe.imageUrl,
    servings,
    calories: Math.round(recipe.calories * servings),
    proteinG: Math.round(recipe.proteinG * servings),
    carbsG: Math.round(recipe.carbsG * servings),
    fatG: Math.round(recipe.fatG * servings),
  };
};

export const assembleDietPlanDays = (
  candidates: Record<PlanSlot, PoolRecipe[]>,
  targetCalories: number,
  seed: string,
): DietPlanDay[] => {
  const random = seededRandom(seed);
  const orders = {} as Record<PlanSlot, PoolRecipe[]>;
  const cursors = {} as Record<PlanSlot, number>;
  for (const slot of PLAN_SLOTS) {
    orders[slot] = shuffled(candidates[slot], random);
    cursors[slot] = 0;
  }

  return Array.from({length: DIET_PLAN_LENGTH_DAYS}, (_, index) => {
    const usedToday = new Set<string>();
    const meals = PLAN_SLOTS.map((slot) => {
      const order = orders[slot];
      let recipe = order[cursors[slot] % order.length];
      for (let step = 1; usedToday.has(recipe.id) && step < order.length;
        step++) {
        recipe = order[(cursors[slot] + step) % order.length];
      }
      cursors[slot] = order.indexOf(recipe) + 1;
      usedToday.add(recipe.id);
      return mealOf(recipe, slot, targetCalories * SLOT_CALORIE_SHARE[slot]);
    });
    return {dayNumber: index + 1, meals};
  });
};
