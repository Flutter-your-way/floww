import {logger} from "firebase-functions";
import {ApiError} from "../common/api.error";
import {normalizeText} from "../common/utils";
import {ymoveApiKey} from "../constants/secrets";
import {
  EXERCISE_VIDEO_MATCH_BASE,
  EXERCISE_VIDEO_MIN_MATCH_SCORE,
  EXERCISE_VIDEO_URL_TTL_MS,
  YMOVE_BASE_URL,
  YMOVE_PREFERRED_TAG,
  YMOVE_RATE_LIMIT_MAX_WAIT_MS,
  YMOVE_RATE_LIMIT_RETRIES,
  YMOVE_SEARCH_PAGE_SIZE,
  YMOVE_TIMEOUT_MS,
} from "../constants/ymove.constants";
import {ExerciseVideo} from "../models/exercise.video.model";
import {ExerciseVideoRequest} from "../validators/exercise.video.validator";

interface YmoveVideo {
  videoUrl?: string;
  videoHlsUrl?: string;
  thumbnailUrl?: string;
  tag?: string;
  orientation?: string;
  isPrimary?: boolean;
}

interface YmoveExercise {
  slug?: string;
  title?: string;
  hasVideo?: boolean;
  videoUrl?: string | null;
  videoHlsUrl?: string | null;
  thumbnailUrl?: string | null;
  videos?: YmoveVideo[];
}

interface YmoveListResponse {
  data?: YmoveExercise[];
}

interface YmoveDetailResponse {
  data?: YmoveExercise;
}

interface YmoveRateLimit {
  retryAfterMs?: number;
}

const RATE_LIMITED = 429;
const PORTRAIT = "portrait";
const YOGA_TYPE = "yoga";

const unavailable = () => new ApiError(
  "VIDEO_UNAVAILABLE",
  "Exercise videos are unavailable right now.",
);

const tokensOf = (value: string): string[] =>
  normalizeText(value).replace(/[^a-z0-9 ]/g, " ").split(" ")
    .filter((token) => token.length > 0);

const matchScore = (query: string, title: string): number => {
  const queryTokens = tokensOf(query);
  const titleTokens = new Set(tokensOf(title));
  if (queryTokens.length === 0 || titleTokens.size === 0) return 0;
  const shared = queryTokens.filter((token) => titleTokens.has(token)).length;
  const overlap = shared / Math.max(queryTokens.length, titleTokens.size);
  if (shared < queryTokens.length) return overlap;
  return EXERCISE_VIDEO_MATCH_BASE +
    overlap * (1 - EXERCISE_VIDEO_MATCH_BASE);
};

/** Tunables from video_config/global; the constants are the defaults. */
export interface YmoveCallOptions {
  retries?: number;
  onRateLimited?: () => void;
  onCall?: () => void;
}

export interface YmoveMatchOptions extends YmoveCallOptions {
  minScore?: number;
  pageSize?: number;
}

export interface YmoveVideoOptions extends YmoveCallOptions {
  preferredTag?: string;
  variantTag?: string | null;
  urlTtlMs?: number;
}

export interface YmoveMatch {
  slug: string;
  title: string;
  score: number;
}

export const ymoveGet = async <T>(
  path: string,
  params: Record<string, string>,
  failure: () => ApiError = unavailable,
  options: YmoveCallOptions = {},
) => {
  const retries = options.retries ?? YMOVE_RATE_LIMIT_RETRIES;
  const url = new URL(`${YMOVE_BASE_URL}${path}`);
  for (const [key, value] of Object.entries(params)) {
    url.searchParams.set(key, value);
  }

  let response: Response;
  for (let attempt = 0; ; attempt++) {
    options.onCall?.();
    try {
      response = await fetch(url, {
        headers: {"X-API-Key": ymoveApiKey.value()},
        signal: AbortSignal.timeout(YMOVE_TIMEOUT_MS),
      });
    } catch (error) {
      logger.error("ymoveGet: request failed", {path, error});
      throw failure();
    }
    if (response.status === RATE_LIMITED) options.onRateLimited?.();
    if (response.status !== RATE_LIMITED || attempt >= retries) break;
    const body = await response.json().catch(() => ({})) as YmoveRateLimit;
    const waitMs = Math.min(
      body.retryAfterMs ?? YMOVE_RATE_LIMIT_MAX_WAIT_MS,
      YMOVE_RATE_LIMIT_MAX_WAIT_MS,
    );
    await new Promise((resolve) => setTimeout(resolve, waitMs));
  }

  if (response.status === 404) return null;
  if (!response.ok) {
    logger.error("ymoveGet: bad response", {path, status: response.status});
    throw failure();
  }
  return await response.json() as T;
};

export const findYmoveMatch = async (
  {kind, queries}: Pick<ExerciseVideoRequest, "kind" | "queries">,
  options: YmoveMatchOptions = {},
): Promise<YmoveMatch | null> => {
  const minScore = options.minScore ?? EXERCISE_VIDEO_MIN_MATCH_SCORE;
  for (const query of queries) {
    const body = await ymoveGet<YmoveListResponse>("/exercises", {
      search: query,
      hasVideo: "true",
      excludeVideos: "1",
      pageSize: `${options.pageSize ?? YMOVE_SEARCH_PAGE_SIZE}`,
      ...(kind === "yoga" ? {exerciseType: YOGA_TYPE} : {}),
    }, unavailable, options);

    let best: YmoveMatch | null = null;
    for (const exercise of body?.data ?? []) {
      const slug = exercise.slug;
      const title = exercise.title ?? "";
      if (!slug || exercise.hasVideo === false) continue;
      const score = matchScore(query, title);
      if (score < minScore) continue;
      if (!best || score > best.score ||
        (score === best.score && title.length < best.title.length)) {
        best = {slug, title, score};
      }
    }
    if (best) return best;
  }
  return null;
};

export const findYmoveSlug = async (
  request: Pick<ExerciseVideoRequest, "kind" | "queries">,
): Promise<string | null> => (await findYmoveMatch(request))?.slug ?? null;

const pickVideo = (
  exercise: YmoveExercise,
  preferredTag: string,
  variantTag: string | null,
): YmoveVideo | null => {
  const videos = (exercise.videos ?? []).filter((video) => video.videoUrl);
  const rankOf = (video: YmoveVideo) =>
    Number(variantTag !== null && video.tag === variantTag) * 4 +
    Number(video.tag === preferredTag) * 2 +
    Number(video.isPrimary === true);
  const ranked = [...videos].sort((a, b) => rankOf(b) - rankOf(a));
  if (ranked.length > 0) return ranked[0];
  if (!exercise.videoUrl) return null;
  return {
    videoUrl: exercise.videoUrl,
    videoHlsUrl: exercise.videoHlsUrl ?? undefined,
    thumbnailUrl: exercise.thumbnailUrl ?? undefined,
    orientation: PORTRAIT,
  };
};

export const fetchYmoveVideo = async (
  slug: string,
  options: YmoveVideoOptions = {},
): Promise<ExerciseVideo | null> => {
  const body = await ymoveGet<YmoveDetailResponse>(
    `/exercises/${encodeURIComponent(slug)}`,
    {},
    unavailable,
    options,
  );
  const exercise = body?.data;
  if (!exercise) return null;

  const video = pickVideo(
    exercise,
    options.preferredTag ?? YMOVE_PREFERRED_TAG,
    options.variantTag ?? null,
  );
  if (!video?.videoUrl) return null;

  return {
    slug,
    title: exercise.title ?? "",
    videoUrl: video.videoUrl,
    hlsUrl: video.videoHlsUrl ?? null,
    thumbnailUrl: video.thumbnailUrl ?? exercise.thumbnailUrl ?? null,
    isPortrait: (video.orientation ?? PORTRAIT) === PORTRAIT,
    expiresAt: new Date(
      Date.now() + (options.urlTtlMs ?? EXERCISE_VIDEO_URL_TTL_MS),
    ).toISOString(),
  };
};
