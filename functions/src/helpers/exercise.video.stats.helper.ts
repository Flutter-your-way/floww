import {FieldValue, Timestamp} from "firebase-admin/firestore";
import {todayKey} from "../common/utils";
import {
  videoEventsCollection,
  videoSlotsCollection,
  videoUsageDailyCollection,
} from "../constants/collections";
import {EXERCISE_VIDEO_EVENT_TTL_MS} from "../constants/ymove.constants";
import {VideoSurface, VideoTier} from "./exercise.video.policy";
import {YmoveMatch} from "./ymove.helper";

export type VideoOutcome =
  | "served"
  | "preview"
  | "locked_plan"
  | "locked_limit"
  | "disabled"
  | "hidden"
  | "miss";

export interface VideoRequestRecord {
  uid: string;
  slotId: string;
  kind: string;
  exerciseKey: string;
  queries: string[];
  queryKey: string;
  surface: VideoSurface | null;
  appVersion: string | null;
  tier: VideoTier;
  outcome: VideoOutcome;
  cacheHit: boolean;
  ymoveCalls: number;
  rateLimited: number;
  /** A fresh auto search ran: its result (null = searched, no match). */
  match?: YmoveMatch | null;
  video?: {slug: string; title: string; thumbnailUrl: string | null} | null;
  eventSampleRate: number;
  now: Date;
}

const inc = (n: number) => FieldValue.increment(n);

/**
 * Stats for the admin's Library, Usage and person tab. Aggregates only: one
 * merge on the slot, one on the UTC day, and a sampled event that expires
 * after 30 days (`expireAt`, the field the TTL policy watches).
 *
 * The functions never write `mode`, `access`, `rev`, `exerciseName` or
 * `source`: those belong to the admin, and a discovered slot reads them as
 * defaults.
 */
export const recordVideoRequest = async (
  record: VideoRequestRecord,
): Promise<void> => {
  const nowIso = record.now.toISOString();
  const miss = record.outcome === "miss";
  const served = record.outcome === "served";
  const locked = record.outcome.startsWith("locked") ||
    record.outcome === "disabled";

  const slot: Record<string, unknown> = {
    kind: record.kind,
    exerciseKey: record.exerciseKey,
    queries: record.queries,
    queryKeys: FieldValue.arrayUnion(record.queryKey),
    stats: {
      requests: inc(1),
      hits: inc(served ? 1 : 0),
      misses: inc(miss ? 1 : 0),
      locked: inc(locked ? 1 : 0),
      lastRequestedAt: nowIso,
    },
    seenAt: nowIso,
  };
  if (record.surface) slot.surfaces = FieldValue.arrayUnion(record.surface);
  if (record.appVersion) slot.lastAppVersion = record.appVersion;
  if (record.match !== undefined) {
    slot.autoMatch = record.match ? {...record.match, matchedAt: nowIso} : null;
  }
  if (record.video) {
    slot.lastVideo = {slug: record.video.slug, title: record.video.title};
    if (record.video.thumbnailUrl) {
      slot.thumbnailUrl = record.video.thumbnailUrl;
    }
  }

  const surfaceKey = record.surface ?? "unknown";
  const day: Record<string, unknown> = {
    day: todayKey(record.now),
    total: inc(1),
    served: inc(served ? 1 : 0),
    locked: inc(locked ? 1 : 0),
    hidden: inc(record.outcome === "hidden" ? 1 : 0),
    misses: inc(miss ? 1 : 0),
    cacheHits: inc(record.cacheHit ? 1 : 0),
    ymoveCalls: inc(record.ymoveCalls),
    rateLimited: inc(record.rateLimited),
    bySurface: {[surfaceKey]: inc(1)},
    byTier: {[record.tier]: inc(1)},
    byOutcome: {[record.outcome]: inc(1)},
    bySlot: {[record.slotId]: inc(1)},
    updatedAt: nowIso,
  };
  if (miss) day.missesBySlot = {[record.slotId]: inc(1)};

  const writes: Promise<unknown>[] = [
    videoSlotsCollection.doc(record.slotId).set(slot, {merge: true}),
    videoUsageDailyCollection.doc(todayKey(record.now)).set(day, {merge: true}),
  ];
  if (record.eventSampleRate > 0 && Math.random() < record.eventSampleRate) {
    writes.push(videoEventsCollection.add({
      uid: record.uid,
      slotId: record.slotId,
      surface: surfaceKey,
      tier: record.tier,
      outcome: record.outcome,
      at: Timestamp.fromDate(record.now),
      expireAt: Timestamp.fromMillis(
        record.now.getTime() + EXERCISE_VIDEO_EVENT_TTL_MS,
      ),
    }));
  }
  await Promise.all(writes);
};
