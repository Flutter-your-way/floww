import {strict as assert} from "node:assert";
import {describe, it} from "node:test";
import {
  AccessInput,
  DEFAULT_VIDEO_POLICY,
  TierPolicy,
  VideoPolicy,
  cacheKeySuffix,
  decideVideoAccess,
  readVideoConfig,
  readVideoPolicy,
  slotControlOf,
  slotIdOf,
  videoAccessOf,
  videoTierOf,
} from "../helpers/exercise.video.policy";
import {videoCacheKeyOf} from "../helpers/exercise.video.cache.helper";
import {exerciseVideoValidator} from "../validators/exercise.video.validator";

const NOW = new Date("2026-12-21T10:00:00.000Z");

const input = (over: Partial<AccessInput> = {}): AccessInput => ({
  enabled: true,
  policy: DEFAULT_VIDEO_POLICY,
  tier: "free",
  override: null,
  slotAccess: "inherit",
  kind: "gym",
  surface: "active_workout",
  now: NOW,
  ...over,
});

const policyWith = (over: Partial<TierPolicy>): VideoPolicy => ({
  tiers: {
    ...DEFAULT_VIDEO_POLICY.tiers,
    free: {...DEFAULT_VIDEO_POLICY.tiers.free, ...over},
  },
});

const allow = {mode: "allow" as const, dailyLimit: 5, until: null};
const deny = {mode: "deny" as const, dailyLimit: null, until: null};

describe("exercise video access precedence", () => {
  it("serves everyone with the defaults, 300 a day, like today", () => {
    assert.deepEqual(decideVideoAccess(input()),
      {ok: true, limit: 300, previewOnly: false});
  });

  it("puts the kill switch first", () => {
    const decision = decideVideoAccess(
      input({enabled: false, override: allow}));
    assert.deepEqual(decision, {ok: false, reason: "disabled", poster: false});
  });

  it("applies a deny override before slot access", () => {
    const decision = decideVideoAccess(
      input({override: deny, slotAccess: "free", tier: "premium"}));
    assert.deepEqual(decision, {ok: false, reason: "disabled", poster: false});
  });

  it("lets an allow override skip every gate with its own limit", () => {
    const decision = decideVideoAccess(input({
      override: allow,
      slotAccess: "premium_only",
      policy: policyWith({enabled: false, previewOnly: true}),
    }));
    assert.deepEqual(decision, {ok: true, limit: 5, previewOnly: false});
  });

  it("ignores an expired override", () => {
    const expired = {...deny, until: "2026-12-01T00:00:00.000Z"};
    assert.equal(decideVideoAccess(input({override: expired})).ok, true);
  });

  it("locks premium-only exercises for free users, with a poster", () => {
    assert.deepEqual(decideVideoAccess(input({slotAccess: "premium_only"})),
      {ok: false, reason: "plan", poster: true});
    assert.equal(decideVideoAccess(
      input({slotAccess: "premium_only", tier: "admin_grant"})).ok, true);
  });

  it("opens free-for-all exercises past the tier gates", () => {
    const decision = decideVideoAccess(input({
      slotAccess: "free",
      policy: policyWith({enabled: false, previewOnly: true}),
    }));
    assert.deepEqual(decision, {ok: true, limit: 300, previewOnly: false});
  });

  it("applies the tier's enabled, kind and surface gates", () => {
    for (const over of [{enabled: false}, {kinds: ["yoga" as const]},
      {surfaces: ["exercise_library" as const]}]) {
      assert.equal(decideVideoAccess(input({policy: policyWith(over)})).ok,
        false);
    }
  });

  it("skips the surface gate for old builds that send none", () => {
    const decision = decideVideoAccess(
      input({surface: null, policy: policyWith({surfaces: []})}));
    assert.equal(decision.ok, true);
  });

  it("uses the tier's limit and preview flag", () => {
    const decision = decideVideoAccess(
      input({policy: policyWith({dailyLimit: 3, previewOnly: true})}));
    assert.deepEqual(decision, {ok: true, limit: 3, previewOnly: true});
  });
});

describe("exercise video tiers", () => {
  const sub = (over: Record<string, unknown> = {}) => ({
    status: "active",
    renewsOn: "2027-01-01T00:00:00.000Z",
    source: "revenuecat",
    ...over,
  });

  it("maps store, grant, revoke and free users", () => {
    assert.equal(videoTierOf(undefined, NOW), "free");
    assert.equal(videoTierOf({subscription: sub()}, NOW), "premium");
    assert.equal(videoTierOf({subscription: sub({source: "admin"})}, NOW),
      "admin_grant");
    assert.equal(videoTierOf({adminAccess: {mode: "grant", until: null}}, NOW),
      "admin_grant");
    assert.equal(videoTierOf({
      subscription: {status: "none", source: "admin"},
      adminAccess: {mode: "revoke"},
    }, NOW), "free");
  });

  it("reads a user override", () => {
    assert.deepEqual(videoAccessOf({videoAccess: {mode: "custom",
      dailyLimit: 4.6}}), {mode: "custom", dailyLimit: 4, until: null});
    assert.equal(videoAccessOf({videoAccess: {mode: "grant"}}), null);
  });
});

describe("exercise video config", () => {
  it("falls back to the constants field by field", () => {
    const config = readVideoConfig({minMatchScore: 0.7, searchPageSize: "x"});
    assert.equal(config.minMatchScore, 0.7);
    assert.equal(config.searchPageSize, 10);
    assert.equal(config.preferredTag, "gym-shot");
    assert.equal(config.version, 0);
    const policy = readVideoPolicy({tiers: {free: {dailyLimit: 5}}});
    assert.equal(policy.tiers.free.dailyLimit, 5);
    assert.deepEqual(policy.tiers.premium, DEFAULT_VIDEO_POLICY.tiers.premium);
  });

  it("keeps today's cache keys until an admin changes something", () => {
    assert.equal(cacheKeySuffix(0, 0, "gym:a"), "");
    assert.equal(cacheKeySuffix(2, 0, "gym:a"), ":r2:v0:gym:a");
    assert.equal(cacheKeySuffix(0, 3, "gym:a"), ":r0:v3");
  });

  it("never shares a changed slot's cache entry with a same-name slot", () => {
    const request = {kind: "gym" as const, queries: ["Active hang"]};
    const keyOf = (slotId: string, rev: number) =>
      videoCacheKeyOf(request, {slotId, rev, version: 0});
    assert.notEqual(keyOf("gym:EX-0058", 1),
      keyOf("gym:cal-wu-active-hang", 1));
    assert.equal(keyOf("gym:EX-0058", 0), keyOf("gym:cal-wu-active-hang", 0));
    assert.equal(keyOf("gym:EX-0058", 0), "ymove-v2:gym:active hang");
  });

  it("falls back to auto when a pin or upload is incomplete", () => {
    assert.equal(slotControlOf("gym:a", {mode: "pinned"}).mode, "auto");
    assert.equal(slotControlOf("gym:a", {mode: "custom_url"}).mode, "auto");
    const pinned = slotControlOf("gym:a", {mode: "pinned", rev: 3,
      pinned: {slug: "bench-press", variantTag: "gym-shot"}});
    assert.equal(pinned.mode, "pinned");
    assert.equal(pinned.rev, 3);
    assert.equal(slotControlOf("gym:a", undefined).exists, false);
  });

  it("builds doc-safe slot ids", () => {
    assert.equal(slotIdOf("gym", "bench/press wide"), "gym:bench_press_wide");
  });
});

describe("exercise video request", () => {
  it("accepts an old build's body unchanged", () => {
    const parsed = exerciseVideoValidator.parse(
      {kind: "gym", queries: ["bench press"]});
    assert.deepEqual(parsed, {kind: "gym", queries: ["bench press"]});
  });

  it("accepts the new fields and drops an unknown surface", () => {
    const parsed = exerciseVideoValidator.parse({
      kind: "yoga",
      queries: ["tree pose"],
      exerciseId: "tree",
      surface: "hologram",
      appVersion: "2.4.0",
    });
    assert.equal(parsed.exerciseId, "tree");
    assert.equal(parsed.surface, undefined);
    assert.equal(parsed.appVersion, "2.4.0");
  });
});
