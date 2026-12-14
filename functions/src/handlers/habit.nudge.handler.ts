import {Request, Response} from "express";
import {logger} from "firebase-functions";
import {sendData} from "../common/api.error";
import {HABIT_NUDGE_DAILY_LIMIT} from "../constants/ai.constants";
import {writeHabitNudge} from "../helpers/habit.nudge.helper";
import {toAiApiError} from "../helpers/openai.helper";
import {
  recordAiTokens,
  releaseAiQuota,
  reserveAiQuota,
} from "../helpers/usage.helper";
import {habitNudgeValidator} from "../validators/habit.nudge.validator";

export const handleHabitNudge = async (req: Request, res: Response) => {
  const input = habitNudgeValidator.parse(req.body);
  const uid = req.user.uid;
  await reserveAiQuota(uid, "habitNudge", HABIT_NUDGE_DAILY_LIMIT);

  try {
    const result = await writeHabitNudge(uid, input);
    await recordAiTokens(uid, "habitNudge", result.usage).catch(
      (usageError) => logger.error(
        "handleHabitNudge: token usage write failed", {usageError}));
    sendData(res, {message: result.message});
  } catch (error) {
    await releaseAiQuota(uid, "habitNudge").catch((releaseError) =>
      logger.error("handleHabitNudge: quota release failed", {releaseError}));
    throw toAiApiError(error, "handleHabitNudge");
  }
};
