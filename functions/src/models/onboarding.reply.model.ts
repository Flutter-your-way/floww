import {z} from "zod";

export const onboardingReplyOutputSchema = z.object({
  reply: z.string(),
});
