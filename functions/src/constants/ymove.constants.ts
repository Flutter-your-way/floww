export const YMOVE_BASE_URL = "https://exercise-api.ymove.app/api/v2";
export const YMOVE_TIMEOUT_MS = 10_000;
export const YMOVE_SEARCH_PAGE_SIZE = 10;
export const YMOVE_PREFERRED_TAG = "gym-shot";

export const YMOVE_FOOD_PROVIDER = "ymove";
export const YMOVE_FOOD_PAGE_SIZE = 25;
export const YMOVE_SHORT_SERVING_LENGTH = 32;
export const YMOVE_USDA_SOURCE = "usda";

export const EXERCISE_VIDEO_KINDS = ["gym", "yoga"] as const;
export const EXERCISE_VIDEO_VERSION = "ymove-v2";
export const EXERCISE_VIDEO_URL_TTL_MS = 24 * 60 * 60 * 1000;
export const EXERCISE_VIDEO_MATCH_TTL_MS = 30 * 24 * 60 * 60 * 1000;
export const EXERCISE_VIDEO_MISS_TTL_MS = 7 * 24 * 60 * 60 * 1000;
export const EXERCISE_VIDEO_DAILY_LIMIT = {premium: 300, free: 300};
export const MAX_EXERCISE_VIDEO_QUERIES = 3;
export const MIN_EXERCISE_VIDEO_QUERY_LENGTH = 2;
export const MAX_EXERCISE_VIDEO_QUERY_LENGTH = 80;
export const YMOVE_RATE_LIMIT_RETRIES = 2;
export const YMOVE_RATE_LIMIT_MAX_WAIT_MS = 5_000;

export const EXERCISE_VIDEO_SURFACES = [
  "active_workout",
  "exercise_library",
  "yoga_class",
  "yoga_lesson",
] as const;
export const EXERCISE_VIDEO_TIERS = ["free", "premium", "admin_grant"] as const;
export const EXERCISE_VIDEO_MODES = [
  "auto",
  "pinned",
  "hidden",
  "custom_url",
] as const;
export const EXERCISE_VIDEO_ACCESS = [
  "inherit",
  "premium_only",
  "free",
] as const;
export const EXERCISE_VIDEO_MATCH_BASE = 0.5;
export const EXERCISE_VIDEO_MIN_MATCH_SCORE = 0.5;
export const EXERCISE_VIDEO_EVENT_SAMPLE_RATE = 1;
export const EXERCISE_VIDEO_CONFIG_MEMO_MS = 60_000;
export const EXERCISE_VIDEO_SLOT_MEMO_MS = 60_000;
export const EXERCISE_VIDEO_EVENT_TTL_MS = 30 * 24 * 60 * 60 * 1000;
export const EXERCISE_VIDEO_QUERY_KEY_LENGTH = 16;
export const MAX_EXERCISE_VIDEO_ID_LENGTH = 200;
export const VIDEO_CONFIG_GLOBAL_DOC = "global";
export const VIDEO_CONFIG_POLICY_DOC = "policy";
