import {z} from "zod";
import {MAX_ONBOARDING_REPLY_INPUT_LENGTH} from "../constants/ai.constants";

export const submitOnboardingValidator = z.object({
  details: z.record(z.string(), z.unknown()),
});

export const completeOnboardingValidator = z.object({
  wearablesConnected: z.boolean(),
});

export const analyzeOnboardingValidator = submitOnboardingValidator;

const replyText = z.string().trim().max(MAX_ONBOARDING_REPLY_INPUT_LENGTH);

export const onboardingReplyValidator = z.object({
  questionId: z.string().trim().min(1).max(60),
  question: replyText.min(1),
  answer: replyText.min(1),
  name: replyText.optional(),
  context: z.array(replyText).max(8).optional(),
  draft: replyText.optional(),
  read: replyText.optional(),
  recent: z.array(replyText).max(4).optional(),
});

export type OnboardingReplyInput = z.infer<typeof onboardingReplyValidator>;
