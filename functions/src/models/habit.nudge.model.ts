import {z} from "zod";

export const habitNudgeOutputSchema = z.object({
  message: z.string(),
});
