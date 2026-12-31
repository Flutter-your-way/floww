export const OPENAI_TIMEOUT_MS = 60_000;
export const OPENAI_MAX_RETRIES = 1;

export const FOOD_SCAN_MODEL = "gpt-5.4-mini";
export const FOOD_SCAN_REASONING_EFFORT = "low";
export const FOOD_SCAN_PROMPT_VERSION = "food-scan-v2";
export const FOOD_SCAN_DAILY_LIMIT = {premium: 30, free: 5};

export const FOOD_SCAN_MIME_TYPES = [
  "image/jpeg",
  "image/png",
  "image/webp",
] as const;
export const MAX_IMAGE_BASE64_LENGTH = 8 * 1024 * 1024;
export const MAX_FOOD_NOTE_LENGTH = 300;

export const WAVE_CHAT_PROMPT_VERSION = "wave-chat-v14";
export const WAVE_CHAT_PROMPT_VERSION_PATTERN = /^wave-chat-v\d+$/;
export const WAVE_CHAT_DAILY_LIMIT = {premium: 60, free: 15};
export const WAVE_CHAT_ROUTES = {
  light: {model: "gpt-5.4-mini", reasoning: "low", maxOutputTokens: 1600},
  deep: {model: "gpt-5.4", reasoning: "medium", maxOutputTokens: 6000},
} as const;
export const WAVE_EVAL_PASS_RATE = 0.9;
export const WAVE_RECENT_FOOD_DAYS = 7;
export const MAX_WAVE_CUSTOM_FOODS = 100;

export const WAVE_CHAT_CLIENT_VERSION = 2;
export const WAVE_GROUP_UNDO_CLIENT_VERSION = 3;
export const MAX_WAVE_MESSAGE_LENGTH = 1000;
export const MAX_WAVE_HISTORY_TURNS = 8;
export const MAX_WAVE_HISTORY_LENGTH = 1000;
export const MAX_WAVE_REPLY_LENGTH = 900;
export const MAX_WAVE_CHUNKS = 4;
export const WAVE_CHUNK_SEPARATOR = "\n\n";
export const MAX_WAVE_LIST_ITEMS = 8;
export const MAX_WAVE_TARGET_LENGTH = 60;
export const MAX_WAVE_ACTIONS = 5;
export const MAX_WAVE_LONG_LIST = 30;
export const WAVE_HISTORY_DAYS = 14;
export const WAVE_WEIGHT_HISTORY_DAYS = 30;
export const MAX_WAVE_HISTORY_LIFTS = 20;
export const MAX_WAVE_NAMED_LIFTS = 10;
export const MAX_WAVE_HISTORY_EVENTS = 5;

export const MAX_WAVE_MEMORIES = 40;
export const MAX_WAVE_PROMPT_MEMORIES = 20;
export const MAX_WAVE_MEMORY_LENGTH = 140;
export const MAX_WAVE_MEMORY_WRITES = 2;
export const MAX_WAVE_MEMORY_FORGETS = 5;

export const WAVE_SUMMARY_MODEL = "gpt-5.4-mini";
export const WAVE_SUMMARY_REASONING_EFFORT = "low";
export const WAVE_SUMMARY_PROMPT_VERSION = "wave-summary-v2";
export const WAVE_SUMMARY_MAX_OUTPUT_TOKENS = 600;
export const MAX_WAVE_SUMMARY_ITEMS = 6;
export const MAX_WAVE_SUMMARY_ITEM_LENGTH = 140;
export const WAVE_SUMMARY_BATCH = 8;
export const WAVE_SUMMARY_SCAN_LIMIT = 120;
export const WAVE_SUMMARY_LOCK_MS = 90_000;
export const MAX_WAVE_SUMMARY_TURN_LENGTH = 400;

export const WAVE_PROFILE_CACHE_TTL_MS = 10 * 60 * 1000;
export const WAVE_PROFILE_CACHE_LIMIT = 500;

export const FOOD_DESCRIBE_MODEL = "gpt-5.4-mini";
export const FOOD_DESCRIBE_REASONING_EFFORT = "low";
export const FOOD_DESCRIBE_PROMPT_VERSION = "food-describe-v1";
export const FOOD_DESCRIBE_DAILY_LIMIT = {premium: 30, free: 5};
export const MIN_FOOD_DESCRIPTION_LENGTH = 2;
export const MAX_FOOD_DESCRIPTION_LENGTH = 300;

export const FOOD_MICROS_MODEL = "gpt-5.4-mini";
export const FOOD_MICROS_REASONING_EFFORT = "low";
export const FOOD_MICROS_PROMPT_VERSION = "food-micros-v1";
export const FOOD_MICROS_DAILY_LIMIT = {premium: 100, free: 100};
export const QUICK_LOG_SERVING = "1 entry";

export const ONBOARDING_ANALYSIS_MODEL = "gpt-5.4-mini";
export const ONBOARDING_ANALYSIS_REASONING_EFFORT = "low";
export const ONBOARDING_ANALYSIS_PROMPT_VERSION = "onboarding-analysis-v1";
export const ONBOARDING_ANALYSIS_DAILY_LIMIT = {premium: 10, free: 10};
export const ONBOARDING_ANALYSIS_INSIGHT_COUNT = 3;
export const MAX_ONBOARDING_DETAILS_LENGTH = 12_000;
export const ONBOARDING_REPLY_MODEL = "gpt-5.4-mini";
export const ONBOARDING_REPLY_REASONING_EFFORT = "none";
export const ONBOARDING_REPLY_MAX_OUTPUT_TOKENS = 200;
export const ONBOARDING_REPLY_DAILY_LIMIT = {premium: 200, free: 200};
export const MAX_ONBOARDING_REPLY_LENGTH = 220;
export const MAX_ONBOARDING_REPLY_INPUT_LENGTH = 300;

export const WORKOUT_PLAN_MODEL = "gpt-5.4-mini";
export const WORKOUT_PLAN_REASONING_EFFORT = "low";
export const WORKOUT_PLAN_PROMPT_VERSION = "workout-plan-v1";
export const WORKOUT_PLAN_DAILY_LIMIT = {premium: 5, free: 3};
export const WORKOUT_PLAN_LENGTH_DAYS = 30;
export const WORKOUT_PLAN_PROGRAM_ID = "wave-30-day-plan";
export const WORKOUT_PLAN_NAME = "Your Workout Plan";
export const HABIT_NUDGE_MODEL = "gpt-5.4-mini";
export const HABIT_NUDGE_REASONING_EFFORT = "none";
export const HABIT_NUDGE_MAX_OUTPUT_TOKENS = 200;
export const HABIT_NUDGE_DAILY_LIMIT = {premium: 30, free: 10};
export const MAX_HABIT_NUDGE_LENGTH = 220;
export const MAX_HABIT_NUDGE_INPUT_LENGTH = 300;

export const MIN_DAILY_QUOTE_LENGTH = 12;
export const MAX_DAILY_QUOTE_LENGTH = 110;
