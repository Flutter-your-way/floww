import {createHash} from "crypto";
import {zodTextFormat} from "openai/helpers/zod";
import {ApiError} from "../common/api.error";
import {
  MAX_ONBOARDING_REPLY_LENGTH,
  ONBOARDING_REPLY_MAX_OUTPUT_TOKENS,
  ONBOARDING_REPLY_MODEL,
  ONBOARDING_REPLY_REASONING_EFFORT,
} from "../constants/ai.constants";
import {onboardingReplyOutputSchema} from "../models/onboarding.reply.model";
import {
  ONBOARDING_REPLY_INSTRUCTIONS,
  buildOnboardingReplyInput,
} from "../prompts/onboarding.reply.prompt";
import {OnboardingReplyInput} from "../validators/onboarding.validator";
import {getOpenAI} from "./openai.helper";
import {AiTokenUsage} from "./usage.helper";

export interface OnboardingReplyResult {
  reply: string;
  usage: AiTokenUsage;
}

const sanitizeReply = (reply: string): string =>
  reply
    .replace(/\s*[\u2014\u2013]\s*/g, ", ")
    .replace(/\s+/g, " ")
    .replace(/,\s*([.!?])/g, "$1")
    .trim()
    .slice(0, MAX_ONBOARDING_REPLY_LENGTH);

export const answerOnboardingReply = async (
  uid: string,
  input: OnboardingReplyInput,
): Promise<OnboardingReplyResult> => {
  const identifier = createHash("sha256").update(uid).digest("hex");
  const response = await getOpenAI().responses.parse({
    model: ONBOARDING_REPLY_MODEL,
    reasoning: {effort: ONBOARDING_REPLY_REASONING_EFFORT},
    max_output_tokens: ONBOARDING_REPLY_MAX_OUTPUT_TOKENS,
    safety_identifier: identifier,
    instructions: ONBOARDING_REPLY_INSTRUCTIONS,
    input: [
      {
        role: "user",
        content: [
          {type: "input_text", text: buildOnboardingReplyInput(input)},
        ],
      },
    ],
    text: {
      format: zodTextFormat(onboardingReplyOutputSchema, "onboarding_reply"),
    },
  });

  const reply = sanitizeReply(response.output_parsed?.reply ?? "");
  if (!reply) {
    throw new ApiError("AI_FAILED", "WAVE could not reply right now.");
  }
  return {
    reply,
    usage: {
      inputTokens: response.usage?.input_tokens ?? 0,
      outputTokens: response.usage?.output_tokens ?? 0,
    },
  };
};
