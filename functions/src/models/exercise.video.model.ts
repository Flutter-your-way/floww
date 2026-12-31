import {z} from "zod";

export const exerciseVideoSchema = z.object({
  slug: z.string(),
  title: z.string(),
  videoUrl: z.string(),
  hlsUrl: z.string().nullable(),
  thumbnailUrl: z.string().nullable(),
  isPortrait: z.boolean(),
  expiresAt: z.string(),
});

export type ExerciseVideo = z.infer<typeof exerciseVideoSchema>;

/**
 * What `/exerciseVideo` returns. A locked preview keeps the poster fields and
 * nulls `videoUrl`/`hlsUrl`; old app builds parse that as "no video".
 */
export type ExerciseVideoPayload = Omit<ExerciseVideo, "videoUrl"> & {
  videoUrl: string | null;
};

export interface ExerciseVideoResponse {
  video: ExerciseVideoPayload | null;
  locked: boolean;
  reason?: "plan" | "limit" | "disabled";
}
