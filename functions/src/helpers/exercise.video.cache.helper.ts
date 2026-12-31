import {logger} from "firebase-functions";
import {hashKey, normalizeText} from "../common/utils";
import {exerciseVideoCacheCollection} from "../constants/collections";
import {
  EXERCISE_VIDEO_MATCH_TTL_MS,
  EXERCISE_VIDEO_MISS_TTL_MS,
  EXERCISE_VIDEO_VERSION,
} from "../constants/ymove.constants";
import {
  ExerciseVideo,
  exerciseVideoSchema,
} from "../models/exercise.video.model";
import {ExerciseVideoRequest} from "../validators/exercise.video.validator";
import {cacheKeySuffix} from "./exercise.video.policy";

export interface CachedExerciseVideo {
  slug: string | null;
  matchedAt: string;
  isMatchFresh: boolean;
  video: ExerciseVideo | null;
}

/**
 * Where a cache entry lives. `rev` (the slot's admin revision) and `version`
 * (video_config/global) join the key only when non-zero, so the defaults keep
 * every key written before the Video Control Center. `slotId` joins with `rev`.
 */
export interface VideoCacheScope {
  slotId: string;
  rev: number;
  version: number;
  matchTtlMs?: number;
  missTtlMs?: number;
}

const DEFAULT_SCOPE: VideoCacheScope = {slotId: "", rev: 0, version: 0};

type CacheRequest = Pick<ExerciseVideoRequest, "kind" | "queries">;

export const videoCacheKeyOf = (
  {kind, queries}: CacheRequest,
  scope: VideoCacheScope = DEFAULT_SCOPE,
) =>
  `${EXERCISE_VIDEO_VERSION}:${kind}:${queries.map(normalizeText).join("|")}` +
  cacheKeySuffix(scope.rev, scope.version, scope.slotId);

const videoDoc = (request: CacheRequest, scope: VideoCacheScope) =>
  exerciseVideoCacheCollection.doc(hashKey(videoCacheKeyOf(request, scope)));

export const readCachedVideo = async (
  request: CacheRequest,
  scope: VideoCacheScope = DEFAULT_SCOPE,
): Promise<CachedExerciseVideo | null> => {
  const snapshot = await videoDoc(request, scope).get();
  if (!snapshot.exists) return null;

  const slug = snapshot.get("slug");
  const matchedAt = snapshot.get("matchedAt") ?? "";
  const matchedAtMs = Date.parse(matchedAt);
  const ttl = slug ?
    scope.matchTtlMs ?? EXERCISE_VIDEO_MATCH_TTL_MS :
    scope.missTtlMs ?? EXERCISE_VIDEO_MISS_TTL_MS;
  const isMatchFresh = Number.isFinite(matchedAtMs) &&
    Date.now() - matchedAtMs <= ttl;

  const parsed = exerciseVideoSchema.safeParse(snapshot.get("video"));
  const video = parsed.success &&
    Date.parse(parsed.data.expiresAt) > Date.now() ? parsed.data : null;

  return {
    slug: typeof slug === "string" ? slug : null,
    matchedAt,
    isMatchFresh,
    video,
  };
};

export const writeCachedVideo = async (
  request: CacheRequest,
  slug: string | null,
  video: ExerciseVideo | null,
  matchedAt: string,
  scope: VideoCacheScope = DEFAULT_SCOPE,
): Promise<void> => {
  await videoDoc(request, scope).set({
    key: videoCacheKeyOf(request, scope),
    slug,
    video,
    matchedAt,
    cachedAt: new Date().toISOString(),
  }).catch((error) =>
    logger.error("writeCachedVideo: cache write failed", {error}));
};
