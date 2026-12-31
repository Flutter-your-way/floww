import {DocumentData} from "firebase-admin/firestore";
import {z} from "zod";
import {recordOf} from "../common/utils";
import {
  EXERCISE_VIDEO_ACCESS,
  EXERCISE_VIDEO_EVENT_SAMPLE_RATE,
  EXERCISE_VIDEO_KINDS,
  EXERCISE_VIDEO_MATCH_TTL_MS,
  EXERCISE_VIDEO_MIN_MATCH_SCORE,
  EXERCISE_VIDEO_MISS_TTL_MS,
  EXERCISE_VIDEO_MODES,
  EXERCISE_VIDEO_SURFACES,
  EXERCISE_VIDEO_TIERS,
  EXERCISE_VIDEO_URL_TTL_MS,
  YMOVE_PREFERRED_TAG,
  YMOVE_RATE_LIMIT_RETRIES,
  YMOVE_SEARCH_PAGE_SIZE,
} from "../constants/ymove.constants";
import {
  adminAccessOf,
  hasPremiumAccess,
  isGrantActive,
} from "./premium.helper";

/**
 * The resolver's precedence as pure code (floww-admin docs/32 §2). The admin
 * console's "Preview as" runs the same table from
 * floww-admin/lib/domain/video.ts; change both together.
 */

export type VideoKind = typeof EXERCISE_VIDEO_KINDS[number];
export type VideoSurface = typeof EXERCISE_VIDEO_SURFACES[number];
export type VideoTier = typeof EXERCISE_VIDEO_TIERS[number];
export type VideoMode = typeof EXERCISE_VIDEO_MODES[number];
export type VideoAccess = typeof EXERCISE_VIDEO_ACCESS[number];
export type LockReason = "plan" | "limit" | "disabled";

const HOUR = 3_600_000;
const DAY = 24 * HOUR;

export const videoConfigSchema = z.object({
  enabled: z.boolean(),
  preferredTag: z.string().trim().min(1).max(40),
  minMatchScore: z.number().min(0).max(1),
  searchPageSize: z.number().int().min(1).max(50),
  urlTtlMs: z.number().int().min(5 * 60_000).max(DAY),
  matchTtlMs: z.number().int().min(HOUR).max(180 * DAY),
  missTtlMs: z.number().int().min(HOUR).max(90 * DAY),
  rateLimitRetries: z.number().int().min(0).max(5),
  eventSampleRate: z.number().min(0).max(1),
});

export type VideoConfigFields = z.infer<typeof videoConfigSchema>;
export type VideoConfig = VideoConfigFields & {version: number};

export const DEFAULT_VIDEO_CONFIG: VideoConfigFields = {
  enabled: true,
  preferredTag: YMOVE_PREFERRED_TAG,
  minMatchScore: EXERCISE_VIDEO_MIN_MATCH_SCORE,
  searchPageSize: YMOVE_SEARCH_PAGE_SIZE,
  urlTtlMs: EXERCISE_VIDEO_URL_TTL_MS,
  matchTtlMs: EXERCISE_VIDEO_MATCH_TTL_MS,
  missTtlMs: EXERCISE_VIDEO_MISS_TTL_MS,
  rateLimitRetries: YMOVE_RATE_LIMIT_RETRIES,
  eventSampleRate: EXERCISE_VIDEO_EVENT_SAMPLE_RATE,
};

const finite = (value: unknown): number | null =>
  typeof value === "number" && Number.isFinite(value) ? value : null;

const text = (value: unknown): string | null =>
  typeof value === "string" && value.length > 0 ? value : null;

export const readVideoConfig = (raw: unknown): VideoConfig => {
  const source = recordOf(raw);
  const fields: Record<string, unknown> = {...DEFAULT_VIDEO_CONFIG};
  const keys = Object.keys(DEFAULT_VIDEO_CONFIG) as
    (keyof VideoConfigFields)[];
  for (const key of keys) {
    const parsed = videoConfigSchema.shape[key].safeParse(source[key]);
    if (parsed.success) fields[key] = parsed.data;
  }
  return {
    ...(fields as VideoConfigFields),
    version: Math.max(0, Math.trunc(finite(source.version) ?? 0)),
  };
};

export const tierPolicySchema = z.object({
  enabled: z.boolean(),
  dailyLimit: z.number().int().min(0).max(10_000),
  surfaces: z.array(z.enum(EXERCISE_VIDEO_SURFACES)),
  kinds: z.array(z.enum(EXERCISE_VIDEO_KINDS)),
  previewOnly: z.boolean(),
});

export type TierPolicy = z.infer<typeof tierPolicySchema>;
export type VideoPolicy = {tiers: Record<VideoTier, TierPolicy>};

const OPEN_TIER: TierPolicy = {
  enabled: true,
  dailyLimit: 300,
  surfaces: [...EXERCISE_VIDEO_SURFACES],
  kinds: [...EXERCISE_VIDEO_KINDS],
  previewOnly: false,
};

export const DEFAULT_VIDEO_POLICY: VideoPolicy = {
  tiers: {
    free: {...OPEN_TIER},
    premium: {...OPEN_TIER},
    admin_grant: {...OPEN_TIER},
  },
};

export const readVideoPolicy = (raw: unknown): VideoPolicy => {
  const tiersRaw = recordOf(recordOf(raw).tiers);
  const tiers = {} as Record<VideoTier, TierPolicy>;
  for (const tier of EXERCISE_VIDEO_TIERS) {
    const tierRaw = recordOf(tiersRaw[tier]);
    const out: Record<string, unknown> = {...DEFAULT_VIDEO_POLICY.tiers[tier]};
    for (const key of Object.keys(OPEN_TIER) as (keyof TierPolicy)[]) {
      const parsed = tierPolicySchema.shape[key].safeParse(tierRaw[key]);
      if (parsed.success) out[key] = parsed.data;
    }
    tiers[tier] = out as TierPolicy;
  }
  return {tiers};
};

export interface VideoAccessOverride {
  mode: "allow" | "deny" | "custom";
  dailyLimit: number | null;
  until: string | null;
}

export const videoAccessOf = (
  user: DocumentData | undefined,
): VideoAccessOverride | null => {
  const raw = recordOf(user?.videoAccess);
  if (raw.mode !== "allow" && raw.mode !== "deny" && raw.mode !== "custom") {
    return null;
  }
  const until = text(raw.until);
  const limit = finite(raw.dailyLimit);
  return {
    mode: raw.mode,
    dailyLimit: limit !== null && limit >= 0 ? Math.trunc(limit) : null,
    until: until && Number.isFinite(Date.parse(until)) ? until : null,
  };
};

export const isOverrideActive = (
  override: VideoAccessOverride | null,
  now: Date,
): override is VideoAccessOverride =>
  override !== null &&
  (override.until === null || now.getTime() < Date.parse(override.until));

export const videoTierOf = (
  user: DocumentData | undefined,
  now: Date = new Date(),
): VideoTier => {
  if (!user) return "free";
  if (hasPremiumAccess(user, now)) {
    return recordOf(user.subscription).source === "admin" ?
      "admin_grant" : "premium";
  }
  return isGrantActive(adminAccessOf(user), now) ? "admin_grant" : "free";
};

export type AccessDecision =
  | {ok: false; reason: LockReason; poster: boolean}
  | {ok: true; limit: number; previewOnly: boolean};

export interface AccessInput {
  enabled: boolean;
  policy: VideoPolicy;
  tier: VideoTier;
  override: VideoAccessOverride | null;
  slotAccess: VideoAccess;
  kind: VideoKind;
  surface: VideoSurface | null;
  now: Date;
}

export const decideVideoAccess = (input: AccessInput): AccessDecision => {
  if (!input.enabled) return {ok: false, reason: "disabled", poster: false};

  const tierPolicy = input.policy.tiers[input.tier];
  const override = isOverrideActive(input.override, input.now) ?
    input.override : null;
  let limit = tierPolicy.dailyLimit;

  if (override?.mode === "deny") {
    return {ok: false, reason: "disabled", poster: false};
  }
  if (override) limit = override.dailyLimit ?? limit;
  if (override?.mode === "allow") return {ok: true, limit, previewOnly: false};

  if (input.slotAccess === "premium_only" && input.tier === "free") {
    return {ok: false, reason: "plan", poster: true};
  }
  if (input.slotAccess === "free") return {ok: true, limit, previewOnly: false};

  const blocked = !tierPolicy.enabled ||
    !tierPolicy.kinds.includes(input.kind) ||
    (input.surface !== null && !tierPolicy.surfaces.includes(input.surface));
  if (blocked) return {ok: false, reason: "plan", poster: true};

  return {ok: true, limit, previewOnly: tierPolicy.previewOnly};
};

export interface PinnedVideo {
  slug: string;
  variantTag: string | null;
}

export interface CustomVideo {
  videoUrl: string;
  thumbnailUrl: string | null;
  isPortrait: boolean;
}

export interface SlotControl {
  id: string;
  exists: boolean;
  mode: VideoMode;
  access: VideoAccess;
  rev: number;
  pinned: PinnedVideo | null;
  customUrl: CustomVideo | null;
  thumbnailUrl: string | null;
  lastVideo: {slug: string; title: string} | null;
}

const oneOf = <T extends string>(
  value: unknown,
  allowed: readonly T[],
  fallback: T,
): T =>
    (allowed as readonly unknown[]).includes(value) ? value as T : fallback;

export const slotControlOf = (
  id: string,
  raw: DocumentData | undefined,
): SlotControl => {
  const data = recordOf(raw);
  const pinned = recordOf(data.pinned);
  const custom = recordOf(data.customUrl);
  const last = recordOf(data.lastVideo);
  const lastSlug = text(last.slug);
  const pinnedSlug = text(pinned.slug);
  const customUrl = text(custom.videoUrl);
  const mode = oneOf(data.mode, EXERCISE_VIDEO_MODES, "auto");
  return {
    id,
    exists: raw !== undefined,
    mode: (mode === "pinned" && !pinnedSlug) ||
      (mode === "custom_url" && !customUrl) ? "auto" : mode,
    access: oneOf(data.access, EXERCISE_VIDEO_ACCESS, "inherit"),
    rev: Math.max(0, Math.trunc(finite(data.rev) ?? 0)),
    pinned: pinnedSlug ?
      {slug: pinnedSlug, variantTag: text(pinned.variantTag)} : null,
    customUrl: customUrl ? {
      videoUrl: customUrl,
      thumbnailUrl: text(custom.thumbnailUrl),
      isPortrait: custom.isPortrait !== false,
    } : null,
    thumbnailUrl: text(data.thumbnailUrl),
    lastVideo: lastSlug ? {slug: lastSlug, title: text(last.title) ?? ""} :
      null,
  };
};

export const slotIdOf = (kind: VideoKind, exerciseKey: string): string =>
  `${kind}:${exerciseKey.replace(/\//g, "_").replace(/\s+/g, "_")}`
    .slice(0, 300);

/**
 * `:r{rev}:v{version}` only when non-zero, so today's keys stay valid. A slot
 * an admin has changed (rev > 0) adds its id: exercises can share the same
 * queries, and one's pin must not be served for another. Untouched slots all
 * auto-match the same queries, so they keep sharing one entry.
 */
export const cacheKeySuffix = (
  rev: number,
  version: number,
  slotId: string,
): string => {
  if (rev > 0) return `:r${rev}:v${version}:${slotId}`;
  return version > 0 ? `:r0:v${version}` : "";
};
