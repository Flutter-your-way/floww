import {createHash} from "crypto";
import {zodTextFormat} from "openai/helpers/zod";
import {ApiError} from "../common/api.error";
import {
  HABIT_NUDGE_MAX_OUTPUT_TOKENS,
  HABIT_NUDGE_MODEL,
  HABIT_NUDGE_REASONING_EFFORT,
  MAX_HABIT_NUDGE_LENGTH,
} from "../constants/ai.constants";
import {habitNudgeOutputSchema} from "../models/habit.nudge.model";
import {
  HABIT_NUDGE_INSTRUCTIONS,
  buildHabitNudgeInput,
} from "../prompts/habit.nudge.prompt";
import {HabitNudgeInput} from "../validators/habit.nudge.validator";
import {getOpenAI} from "./openai.helper";
import {AiTokenUsage} from "./usage.helper";

export interface HabitNudgeResult {
  message: string;
  usage: AiTokenUsage;
}

const sanitizeMessage = (message: string): string =>
  message
    .replace(/\s*[—–]\s*/g, ", ")
    .replace(/\s+/g, " ")
    .replace(/,\s*([.!?])/g, "$1")
    .trim()
    .slice(0, MAX_HABIT_NUDGE_LENGTH);

export const writeHabitNudge = async (
  uid: string,
  input: HabitNudgeInput,
): Promise<HabitNudgeResult> => {
  const identifier = createHash("sha256").update(uid).digest("hex");
  const response = await getOpenAI().responses.parse({
    model: HABIT_NUDGE_MODEL,
    reasoning: {effort: HABIT_NUDGE_REASONING_EFFORT},
    max_output_tokens: HABIT_NUDGE_MAX_OUTPUT_TOKENS,
    safety_identifier: identifier,
    instructions: HABIT_NUDGE_INSTRUCTIONS,
    input: [
      {
        role: "user",
        content: [{type: "input_text", text: buildHabitNudgeInput(input)}],
      },
    ],
    text: {format: zodTextFormat(habitNudgeOutputSchema, "habit_nudge")},
  });

  const message = sanitizeMessage(response.output_parsed?.message ?? "");
  if (!message) {
    throw new ApiError("AI_FAILED", "WAVE could not write a nudge right now.");
  }
  return {
    message,
    usage: {
      inputTokens: response.usage?.input_tokens ?? 0,
      outputTokens: response.usage?.output_tokens ?? 0,
    },
  };
};
