import {Request, Response} from "express";
import {logger} from "firebase-functions";
import {sendData} from "../common/api.error";
import {dietPlanDoc} from "../constants/collections";
import {
  DIET_PLAN_DAILY_LIMIT,
  DIET_PLAN_VERSION,
} from "../constants/diet.plan.constants";
import {buildDietPlan, loadDietPreferences} from "../helpers/diet.plan.helper";
import {preferencesKeyOf} from "../helpers/diet.plan.rules.helper";
import {releaseAiQuota, reserveAiQuota} from "../helpers/usage.helper";
import {dietPlanSchema} from "../models/diet.plan.model";
import {dietPlanValidator} from "../validators/diet.plan.validator";

export const handleDietPlan = async (req: Request, res: Response) => {
  const {startDate, calories} = dietPlanValidator.parse(req.body);
  const uid = req.user.uid;

  const preferences = await loadDietPreferences(uid);
  const doc = dietPlanDoc(uid);
  const stored = dietPlanSchema.safeParse((await doc.get()).data());
  if (stored.success &&
    stored.data.version === DIET_PLAN_VERSION &&
    stored.data.startDate === startDate &&
    stored.data.preferencesKey === preferencesKeyOf(preferences)) {
    sendData(res, stored.data);
    return;
  }

  await reserveAiQuota(uid, "dietPlan", DIET_PLAN_DAILY_LIMIT);

  let plan;
  try {
    plan = await buildDietPlan(uid, startDate, calories, preferences);
  } catch (error) {
    await releaseAiQuota(uid, "dietPlan").catch((releaseError) =>
      logger.error("handleDietPlan: quota release failed", {releaseError}));
    throw error;
  }

  await doc.set(plan);
  sendData(res, plan);
};
