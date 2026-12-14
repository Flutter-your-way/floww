import {z} from "zod";

export const onboardingInsightSchema = z.object({
  title: z.string(),
  body: z.string(),
});

export const onboardingAnalysisOutputSchema = z.object({
  headline: z.string(),
  summary: z.string(),
  insights: z.array(onboardingInsightSchema),
});

export const onboardingAnalysisSchema = onboardingAnalysisOutputSchema;

export type OnboardingInsight = z.infer<typeof onboardingInsightSchema>;
export type OnboardingAnalysis = z.infer<typeof onboardingAnalysisSchema>;
export type OnboardingAnalysisOutput =
  z.infer<typeof onboardingAnalysisOutputSchema>;
