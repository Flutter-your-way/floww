import {logger} from "firebase-functions";
import {videoConfigCollection} from "../constants/collections";
import {
  EXERCISE_VIDEO_CONFIG_MEMO_MS,
  VIDEO_CONFIG_GLOBAL_DOC,
  VIDEO_CONFIG_POLICY_DOC,
} from "../constants/ymove.constants";
import {
  DEFAULT_VIDEO_POLICY,
  VideoConfig,
  VideoPolicy,
  readVideoConfig,
  readVideoPolicy,
} from "./exercise.video.policy";

export interface VideoSettings {
  config: VideoConfig;
  policy: VideoPolicy;
}

let memo: {at: number; settings: VideoSettings} | null = null;

/**
 * `video_config/global` and `video_config/policy`, held for 60 s per
 * instance. Missing docs are today's constants. A failed read falls back to
 * the last good value, else the defaults, so the admin's config can never
 * take videos down.
 */
export const loadVideoSettings = async (
  now: number = Date.now(),
): Promise<VideoSettings> => {
  if (memo && now - memo.at < EXERCISE_VIDEO_CONFIG_MEMO_MS) {
    return memo.settings;
  }
  try {
    const [global, policy] = await Promise.all([
      videoConfigCollection.doc(VIDEO_CONFIG_GLOBAL_DOC).get(),
      videoConfigCollection.doc(VIDEO_CONFIG_POLICY_DOC).get(),
    ]);
    const settings = {
      config: readVideoConfig(global.data()),
      policy: readVideoPolicy(policy.data()),
    };
    memo = {at: now, settings};
    return settings;
  } catch (error) {
    logger.error("loadVideoSettings: read failed, using fallback", {error});
    return memo?.settings ?? {
      config: readVideoConfig(undefined),
      policy: DEFAULT_VIDEO_POLICY,
    };
  }
};
