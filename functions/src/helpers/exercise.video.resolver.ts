import {DocumentData} from "firebase-admin/firestore";
import {ApiError} from "../common/api.error";
import {hashKey, normalizeText} from "../common/utils";
import {usersCollection, videoSlotsCollection} from "../constants/collections";
import {EXERCISE_VIDEO_QUERY_KEY_LENGTH} from "../constants/ymove.constants";
import {
  ExerciseVideo,
  ExerciseVideoPayload,
  ExerciseVideoResponse,
} from "../models/exercise.video.model";
import {ExerciseVideoRequest} from "../validators/exercise.video.validator";
import {readCachedVideo, writeCachedVideo} from "./exercise.video.cache.helper";
import {loadVideoSettings} from "./exercise.video.config.helper";
import {
  SlotControl,
  VideoConfig,
  decideVideoAccess,
  slotControlOf,
  slotIdOf,
  videoAccessOf,
  videoTierOf,
} from "./exercise.video.policy";
import {
  VideoOutcome,
  VideoRequestRecord,
  recordVideoRequest,
} from "./exercise.video.stats.helper";
import {releaseAiQuota, reserveAiQuota} from "./usage.helper";
import {
  YmoveCallOptions,
  YmoveMatch,
  fetchYmoveVideo,
  findYmoveMatch,
} from "./ymove.helper";

/**
 * POST /exerciseVideo, resolved in the order of floww-admin docs/32 §2:
 * kill switch → user override → slot access → plan tier → daily limit →
 * slot mode → preview-only. `track` writes the stats; the handler calls it
 * after the response is sent, and it never throws.
 */
export interface ResolvedExerciseVideo {
  response: ExerciseVideoResponse;
  track: () => Promise<void>;
}

interface FoundSlot {
  control: SlotControl;
  exerciseKey: string;
  queryKey: string;
}

export const queryKeyOf = (queries: string[]): string =>
  hashKey(queries.map(normalizeText).join("|"))
    .slice(0, EXERCISE_VIDEO_QUERY_KEY_LENGTH);

const CATALOG_SOURCES = ["gym_catalog", "calisthenics", "yoga_postures"];

/**
 * A request with an id uses `{kind}:{id}`. An old build has none, so the
 * slot is found by its query key: a catalog slot first (so a pin there
 * reaches old builds), else the discovered `{kind}:q:{key}` slot.
 */
const findSlot = async (request: ExerciseVideoRequest): Promise<FoundSlot> => {
  const queryKey = queryKeyOf(request.queries);
  if (request.exerciseId) {
    const id = slotIdOf(request.kind, request.exerciseId);
    const snapshot = await videoSlotsCollection.doc(id).get();
    return {
      control: slotControlOf(id, snapshot.exists ? snapshot.data() : undefined),
      exerciseKey: request.exerciseId,
      queryKey,
    };
  }

  const matches = await videoSlotsCollection
    .where("queryKeys", "array-contains", queryKey)
    .limit(10)
    .get();
  const sameKind = matches.docs.filter((doc) =>
    doc.get("kind") === request.kind || doc.id.startsWith(`${request.kind}:`));
  const best = sameKind.find((doc) =>
    CATALOG_SOURCES.includes(doc.get("source"))) ?? sameKind[0];
  if (best) {
    const data = best.data();
    return {
      control: slotControlOf(best.id, data),
      exerciseKey: typeof data.exerciseKey === "string" ?
        data.exerciseKey : best.id.slice(best.id.indexOf(":") + 1),
      queryKey,
    };
  }
  const exerciseKey = `q:${queryKey}`;
  return {
    control: slotControlOf(slotIdOf(request.kind, exerciseKey), undefined),
    exerciseKey,
    queryKey,
  };
};

const posterOf = (
  slot: SlotControl,
  config: VideoConfig,
  now: Date,
): ExerciseVideoPayload | null => {
  const thumbnailUrl = slot.customUrl?.thumbnailUrl ?? slot.thumbnailUrl;
  if (!thumbnailUrl) return null;
  return {
    slug: slot.lastVideo?.slug ?? slot.id,
    title: slot.lastVideo?.title ?? "",
    videoUrl: null,
    hlsUrl: null,
    thumbnailUrl,
    isPortrait: slot.customUrl?.isPortrait ?? true,
    expiresAt: new Date(now.getTime() + config.urlTtlMs).toISOString(),
  };
};

interface VideoLookup {
  video: ExerciseVideo | null;
  cacheHit: boolean;
  match?: YmoveMatch | null;
}

const lookupVideo = async (
  request: ExerciseVideoRequest,
  slot: SlotControl,
  config: VideoConfig,
  calls: YmoveCallOptions,
  now: Date,
): Promise<VideoLookup> => {
  if (slot.mode === "custom_url" && slot.customUrl) {
    return {
      cacheHit: false,
      video: {
        slug: `custom:${slot.id}`,
        title: slot.lastVideo?.title ?? "",
        videoUrl: slot.customUrl.videoUrl,
        hlsUrl: null,
        thumbnailUrl: slot.customUrl.thumbnailUrl,
        isPortrait: slot.customUrl.isPortrait,
        expiresAt: new Date(now.getTime() + config.urlTtlMs).toISOString(),
      },
    };
  }

  const scope = {
    slotId: slot.id,
    rev: slot.rev,
    version: config.version,
    matchTtlMs: config.matchTtlMs,
    missTtlMs: config.missTtlMs,
  };
  const cached = await readCachedVideo(request, scope);
  if (cached?.video) return {video: cached.video, cacheHit: true};
  const pinned = slot.mode === "pinned" ? slot.pinned : null;
  if (!pinned && cached?.isMatchFresh && cached.slug === null) {
    return {video: null, cacheHit: true};
  }

  let match: YmoveMatch | null | undefined;
  let slug: string | null;
  if (pinned) {
    slug = pinned.slug;
  } else if (cached?.isMatchFresh) {
    slug = cached.slug;
  } else {
    match = await findYmoveMatch(request, {
      ...calls,
      minScore: config.minMatchScore,
      pageSize: config.searchPageSize,
    });
    slug = match?.slug ?? null;
  }
  const video = slug ? await fetchYmoveVideo(slug, {
    ...calls,
    preferredTag: config.preferredTag,
    variantTag: pinned?.variantTag ?? null,
    urlTtlMs: config.urlTtlMs,
  }) : null;

  const matchedAt = match === undefined && cached?.isMatchFresh ?
    cached.matchedAt : now.toISOString();
  await writeCachedVideo(request, slug, video, matchedAt, scope);
  return {video, cacheHit: false, match};
};

const isQuotaError = (error: unknown) =>
  error instanceof ApiError && error.code === "QUOTA_EXCEEDED";

export const resolveExerciseVideo = async (
  uid: string,
  request: ExerciseVideoRequest,
): Promise<ResolvedExerciseVideo> => {
  const now = new Date();
  const surface = request.surface ?? null;
  const isLegacy = !request.surface && !request.exerciseId;
  const [{config, policy}, slot, user] = await Promise.all([
    loadVideoSettings(now.getTime()),
    findSlot(request),
    usersCollection.doc(uid).get(),
  ]);
  const userData: DocumentData | undefined = user.data();
  const tier = videoTierOf(userData, now);
  const counters = {ymoveCalls: 0, rateLimited: 0};
  const calls: YmoveCallOptions = {
    retries: config.rateLimitRetries,
    onCall: () => counters.ymoveCalls++,
    onRateLimited: () => counters.rateLimited++,
  };

  const finish = (
    response: ExerciseVideoResponse,
    outcome: VideoOutcome,
    extra: Partial<VideoRequestRecord> = {},
  ): ResolvedExerciseVideo => {
    const record: VideoRequestRecord = {
      uid,
      slotId: slot.control.id,
      kind: request.kind,
      exerciseKey: slot.exerciseKey,
      queries: request.queries,
      queryKey: slot.queryKey,
      surface,
      appVersion: request.appVersion ?? null,
      tier,
      outcome,
      cacheHit: false,
      ymoveCalls: counters.ymoveCalls,
      rateLimited: counters.rateLimited,
      eventSampleRate: config.eventSampleRate,
      now,
      ...extra,
    };
    return {response, track: () => recordVideoRequest(record)};
  };

  const access = decideVideoAccess({
    enabled: config.enabled,
    policy,
    tier,
    override: videoAccessOf(userData),
    slotAccess: slot.control.access,
    kind: request.kind,
    surface,
    now,
  });
  if (!access.ok) {
    const video = access.poster ? posterOf(slot.control, config, now) : null;
    return finish(
      {video, locked: true, reason: access.reason},
      access.reason === "disabled" ? "disabled" : "locked_plan",
    );
  }

  try {
    await reserveAiQuota(uid, "exerciseVideo", {
      premium: access.limit,
      free: access.limit,
    });
  } catch (error) {
    if (isQuotaError(error) && !isLegacy) {
      return finish({video: null, locked: true, reason: "limit"},
        "locked_limit");
    }
    throw error;
  }

  const release = () => releaseAiQuota(uid, "exerciseVideo").catch(() => {
    return undefined;
  });

  if (slot.control.mode === "hidden") {
    await release();
    return finish({video: null, locked: false}, "hidden");
  }

  let lookup: VideoLookup;
  try {
    lookup = await lookupVideo(request, slot.control, config, calls, now);
  } catch (error) {
    await release();
    throw error;
  }

  const shown = lookup.video ? {
    slug: lookup.video.slug,
    title: lookup.video.title,
    thumbnailUrl: lookup.video.thumbnailUrl,
  } : null;
  const extra: Partial<VideoRequestRecord> = {
    cacheHit: lookup.cacheHit,
    match: slot.control.mode === "auto" ? lookup.match : undefined,
    video: slot.control.mode === "custom_url" ? null : shown,
  };

  if (!lookup.video) {
    await release();
    return finish({video: null, locked: false}, "miss", extra);
  }
  if (access.previewOnly) {
    return finish({
      video: {...lookup.video, videoUrl: null, hlsUrl: null},
      locked: true,
      reason: "plan",
    }, "preview", extra);
  }
  return finish({video: lookup.video, locked: false}, "served", extra);
};
