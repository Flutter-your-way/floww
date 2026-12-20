import {DocumentData, DocumentReference} from "firebase-admin/firestore";
import {logger} from "firebase-functions";
import {zodTextFormat} from "openai/helpers/zod";
import {ApiError} from "../common/api.error";
import {
  hashKey,
  normalizeText,
  numberOf,
  recordOf,
  toAmount,
  toAmounts,
} from "../common/utils";
import {
  FOOD_MICROS_DAILY_LIMIT,
  FOOD_MICROS_MODEL,
  FOOD_MICROS_PROMPT_VERSION,
  FOOD_MICROS_REASONING_EFFORT,
  MAX_FOOD_DESCRIPTION_LENGTH,
  QUICK_LOG_SERVING,
} from "../constants/ai.constants";
import {firestore, foodMicrosCacheCollection} from "../constants/collections";
import {
  FoodMicros,
  foodMicrosEstimateSchema,
  foodMicrosSchema,
} from "../models/food.model";
import {
  FOOD_MICROS_INSTRUCTIONS,
  FoodMicrosInput,
  buildFoodMicrosInput,
} from "../prompts/food.micros.prompt";
import {getOpenAI} from "./openai.helper";
import {
  recordAiTokens,
  releaseAiQuota,
  reserveAiQuota,
} from "./usage.helper";

const PER_100G = 100;
const MICRO_DIGITS = 3;
const SODIUM = "sodiumMg";

export interface FoodMicrosRequest {
  input: FoodMicrosInput;
  factor: number;
}

const nutritionOf = (log: DocumentData | undefined) =>
  recordOf(log?.nutrition);

export const hasMicros = (log: DocumentData | undefined): boolean => {
  const {vitamins, minerals} = nutritionOf(log);
  return [
    ...Object.values(recordOf(vitamins)),
    ...Object.entries(recordOf(minerals))
      .filter(([key]) => key !== SODIUM)
      .map(([, value]) => value),
  ].some((value) => numberOf(value) > 0);
};

export const microsRequestOf = (
  log: DocumentData | undefined,
): FoodMicrosRequest | null => {
  if (!log || log.source !== "manual" || hasMicros(log)) return null;
  const name = typeof log.name === "string" ? log.name.trim() : "";
  const macros = recordOf(nutritionOf(log).macros);
  const calories = numberOf(macros.calories);
  const weightG = numberOf(log.servingWeightG);
  const serving = `${log.servingDescription ?? ""}`.trim();
  if (!name || calories <= 0) return null;
  if (weightG <= 0 && serving === QUICK_LOG_SERVING) return null;

  const factor = weightG > 0 ? weightG / PER_100G : 1;
  const perBasis = (value: unknown, digits = 0) =>
    toAmount(numberOf(value) / factor, digits);
  return {
    factor,
    input: {
      name: name.slice(0, MAX_FOOD_DESCRIPTION_LENGTH),
      amount: weightG > 0 ?
        `${PER_100G} g` :
        (serving || "1 serving").slice(0, MAX_FOOD_DESCRIPTION_LENGTH),
      calories: perBasis(calories),
      proteinG: perBasis(macros.proteinG),
      carbsG: perBasis(macros.carbsG),
      fatG: perBasis(macros.fatG),
    },
  };
};

const scaledBy = <T extends Record<string, number>>(
  values: T,
  factor: number,
): T => toAmounts(Object.fromEntries(
  Object.entries(values).map(([key, value]) => [key, value * factor]),
) as T, MICRO_DIGITS);

export const scaleMicros = (
  micros: FoodMicros,
  factor: number,
): FoodMicros => ({
  vitamins: scaledBy(micros.vitamins, factor),
  minerals: scaledBy(micros.minerals, factor),
});

const cacheDoc = (input: FoodMicrosInput) => foodMicrosCacheCollection.doc(
  hashKey([
    FOOD_MICROS_PROMPT_VERSION,
    normalizeText(input.name),
    normalizeText(input.amount),
    input.calories,
  ].join(":")));

const requestEstimate = async (
  uid: string,
  input: FoodMicrosInput,
): Promise<FoodMicros> => {
  await reserveAiQuota(uid, "foodMicros", FOOD_MICROS_DAILY_LIMIT);
  let response;
  try {
    response = await getOpenAI().responses.parse({
      model: FOOD_MICROS_MODEL,
      reasoning: {effort: FOOD_MICROS_REASONING_EFFORT},
      instructions: FOOD_MICROS_INSTRUCTIONS,
      input: [
        {
          role: "user",
          content: [{type: "input_text", text: buildFoodMicrosInput(input)}],
        },
      ],
      text: {format: zodTextFormat(foodMicrosEstimateSchema, "food_micros")},
    });
  } catch (error) {
    await releaseAiQuota(uid, "foodMicros").catch((releaseError) =>
      logger.error("requestEstimate: quota release failed", {releaseError}));
    throw error;
  }

  await recordAiTokens(uid, "foodMicros", {
    inputTokens: response.usage?.input_tokens ?? 0,
    outputTokens: response.usage?.output_tokens ?? 0,
  }).catch((usageError) =>
    logger.error("requestEstimate: token usage write failed", {usageError}));

  const estimate = response.output_parsed;
  if (!estimate) {
    throw new ApiError("AI_FAILED", "WAVE could not estimate this food.");
  }
  return scaleMicros(estimate, 1);
};

const estimateMicros = async (
  uid: string,
  input: FoodMicrosInput,
): Promise<FoodMicros> => {
  const doc = cacheDoc(input);
  const cached = foodMicrosSchema.safeParse((await doc.get()).get("micros"));
  if (cached.success) return cached.data;

  const micros = await requestEstimate(uid, input);
  await doc.set({micros, cachedAt: new Date().toISOString()}).catch((error) =>
    logger.error("estimateMicros: cache write failed", {error}));
  return micros;
};

export const fillFoodLogMicros = async (
  uid: string,
  ref: DocumentReference,
  log: DocumentData | undefined,
): Promise<void> => {
  const request = microsRequestOf(log);
  if (!request) return;
  const micros = await estimateMicros(uid, request.input);

  await firestore.runTransaction(async (transaction) => {
    const current = (await transaction.get(ref)).data();
    const latest = microsRequestOf(current);
    if (!latest ||
      JSON.stringify(latest.input) !== JSON.stringify(request.input)) return;

    const {vitamins, minerals} = scaleMicros(micros, latest.factor);
    const sodiumMg =
      numberOf(recordOf(nutritionOf(current).minerals)[SODIUM]);
    const nutrition = {vitamins, minerals: {...minerals, sodiumMg}};
    if (!hasMicros({nutrition})) return;
    transaction.update(ref, {
      "nutrition.vitamins": nutrition.vitamins,
      "nutrition.minerals": nutrition.minerals,
    });
  });
};
