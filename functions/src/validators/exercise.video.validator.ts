import {z} from "zod";
import {
  EXERCISE_VIDEO_KINDS,
  EXERCISE_VIDEO_SURFACES,
  MAX_EXERCISE_VIDEO_ID_LENGTH,
  MAX_EXERCISE_VIDEO_QUERIES,
  MAX_EXERCISE_VIDEO_QUERY_LENGTH,
  MIN_EXERCISE_VIDEO_QUERY_LENGTH,
} from "../constants/ymove.constants";

/**
 * `exerciseId`, `surface` and `appVersion` are optional: app builds from
 * before the Video Control Center send only `{kind, queries}` and must keep
 * the exact same behaviour. An unknown surface from a newer build is dropped
 * rather than rejected, so the request still gets a video.
 */
export const exerciseVideoValidator = z.object({
  kind: z.enum(EXERCISE_VIDEO_KINDS),
  queries: z.array(
    z.string().trim()
      .min(MIN_EXERCISE_VIDEO_QUERY_LENGTH)
      .max(MAX_EXERCISE_VIDEO_QUERY_LENGTH),
  ).min(1).max(MAX_EXERCISE_VIDEO_QUERIES),
  exerciseId: z.string().trim().min(1).max(MAX_EXERCISE_VIDEO_ID_LENGTH)
    .optional().catch(undefined),
  surface: z.enum(EXERCISE_VIDEO_SURFACES).optional().catch(undefined),
  appVersion: z.string().trim().max(40).optional().catch(undefined),
});

export type ExerciseVideoRequest = z.infer<typeof exerciseVideoValidator>;
