import {Request, Response} from "express";
import {logger} from "firebase-functions";
import {ApiError, sendData} from "../common/api.error";
import {
  ONBOARDING_ANALYSIS_DAILY_LIMIT,
  ONBOARDING_REPLY_DAILY_LIMIT,
} from "../constants/ai.constants";
import {
  ONBOARDING_BLUEPRINT_DOC,
  USER_COLLECTIONS,
  firestore,
  onboardingDetailsCollection,
  userCollection,
  usersCollection,
} from "../constants/collections";
import {
  NutritionTargets,
  nutritionTargetsOf,
  saveNutritionTargets,
} from "../helpers/nutrition.goal.helper";
import {
  OnboardingAnalysisResult,
  analyzeOnboardingProfile,
  fallbackOnboardingAnalysis,
} from "../helpers/onboarding.analysis.helper";
import {
  OnboardingBlueprint,
  answersHashOf,
  applyTargetEdits,
  baselineBlueprintOf,
  blueprintRangesOf,
  detailsWithBlueprint,
  targetEditsOf,
} from "../helpers/onboarding.blueprint.helper";
import {addDaysToKey} from "../common/utils";
import {HealthDay, RULES, bodyOf} from "../helpers/floww.engine.helper";
import {healthDayOf} from "../helpers/floww.inputs.helper";
import {
  UNDERAGE_MESSAGE,
  isUnderage,
} from "../helpers/health.screening.helper";
import {
  recordAiTokens,
  releaseAiQuota,
  reserveAiQuota,
} from "../helpers/usage.helper";
import {clockOf, loadActiveUser} from "../helpers/user.clock.helper";
import {answerOnboardingReply} from "../helpers/onboarding.reply.helper";
import {toAiApiError} from "../helpers/openai.helper";
import {
  analyzeOnboardingValidator,
  completeOnboardingValidator,
  onboardingReplyValidator,
  submitOnboardingValidator,
} from "../validators/onboarding.validator";

const blueprintDoc = (uid: string) =>
  userCollection(uid, USER_COLLECTIONS.targets).doc(ONBOARDING_BLUEPRINT_DOC);

const answersOf = (details: Record<string, unknown>) => {
  if (isUnderage(details)) {
    throw new ApiError("INVALID_REQUEST", UNDERAGE_MESSAGE);
  }
  return Object.fromEntries(
    Object.entries(details).filter(([key]) => key !== "blueprint"),
  );
};

const historyBodyOf = async (uid: string): Promise<number | null> => {
  try {
    const user = await loadActiveUser(uid);
    if (!user) return null;
    const {today} = clockOf(user);
    const snapshot = await userCollection(uid, USER_COLLECTIONS.healthLogs)
      .where("date", ">=", addDaysToKey(today, -(RULES.hrvBaseline - 1)))
      .where("date", "<=", today)
      .get();
    const health = snapshot.docs
      .map((doc) => healthDayOf(doc.data()))
      .filter((log): log is HealthDay => log !== null);
    const nights = health.filter((log) =>
      log.date < today && (log.sleepMinutes > 0 || (log.hrvMs ?? 0) > 0 ||
        (log.restingHeartRate ?? 0) > 0)).length;
    if (nights < RULES.learningDays) return null;
    return bodyOf({
      today,
      nowMs: Date.now(),
      health,
      foodDays: [],
      waterMl: 0,
      calorieTarget: 0,
      proteinTarget: 0,
      waterTargetMl: 0,
      sleepNeedHours: null,
      stepsTarget: null,
      sessions: [],
      plannedMinutes: null,
      planDailyLoad: null,
      memberSince: null,
      recentStates: [],
      wakeState: null,
    }).score;
  } catch (error) {
    logger.warn("historyBodyOf: health history unavailable", {error});
    return null;
  }
};

const savedBlueprintOf = async (
  uid: string,
  answers: Record<string, unknown>,
): Promise<OnboardingBlueprint> => {
  const saved = (await blueprintDoc(uid).get()).data();
  const matches = saved !== undefined &&
    saved.answersHash === answersHashOf(answers) &&
    saved.blueprint !== undefined &&
    recordOfBlueprint(saved.blueprint).startingPoint !== undefined;
  return matches ?
    saved.blueprint as OnboardingBlueprint :
    baselineBlueprintOf(answers, await historyBodyOf(uid));
};

const recordOfBlueprint = (value: unknown): Record<string, unknown> =>
  value !== null && typeof value === "object" ?
    value as Record<string, unknown> :
    {};

export const handleSubmitOnboarding = async (req: Request, res: Response) => {
  const {details} = submitOnboardingValidator.parse(req.body);
  const uid = req.user.uid;
  const now = new Date().toISOString();
  const answers = answersOf(details);
  const baseline = await savedBlueprintOf(uid, answers);
  const blueprint = applyTargetEdits(
    answers,
    baseline,
    nutritionTargetsOf(detailsWithBlueprint(answers, baseline)),
    targetEditsOf(answers),
  );
  const stored = {...detailsWithBlueprint(answers, blueprint), uid};

  await firestore.runTransaction(async (transaction) => {
    const user = await loadActiveUser(uid, transaction);
    if (!user) throw new ApiError("UNAUTHORIZED", "Please sign in again.");
    transaction.set(onboardingDetailsCollection.doc(uid), stored);
    transaction.update(usersCollection.doc(uid), {
      answersSubmitted: true,
      updatedAt: now,
    });
  });

  const targets = await saveNutritionTargets(uid, stored);
  sendData(res, {submitted: true, targets});
};

export const handleCompleteOnboarding = async (
  req: Request,
  res: Response,
) => {
  const {wearablesConnected} = completeOnboardingValidator.parse(req.body);
  const uid = req.user.uid;
  const now = new Date().toISOString();

  await firestore.runTransaction(async (transaction) => {
    const user = await loadActiveUser(uid, transaction);
    if (!user) throw new ApiError("UNAUTHORIZED", "Please sign in again.");
    const details = await transaction.get(onboardingDetailsCollection.doc(uid));
    if (!details.exists) {
      throw new ApiError("INVALID_REQUEST", "Finish the questionnaire first.");
    }
    transaction.update(details.ref, {
      "targetsPermissions.wearablesConnected": wearablesConnected,
      "updatedAt": now,
    });
    transaction.update(usersCollection.doc(uid), {
      onboardingCompleted: true,
      updatedAt: now,
    });
  });

  sendData(res, {completed: true});
};

const aiAnalysisOf = async (
  uid: string,
  answers: Record<string, unknown>,
  targets: NutritionTargets,
  blueprint: OnboardingBlueprint,
): Promise<OnboardingAnalysisResult | null> => {
  try {
    await reserveAiQuota(uid, "onboardingAnalysis",
      ONBOARDING_ANALYSIS_DAILY_LIMIT);
  } catch (error) {
    logger.warn("handleAnalyzeOnboarding: quota unavailable", {error});
    return null;
  }

  try {
    const result = await analyzeOnboardingProfile(answers, targets, blueprint);
    await recordAiTokens(uid, "onboardingAnalysis", result.usage).catch(
      (usageError) => logger.error(
        "handleAnalyzeOnboarding: token usage write failed", {usageError}));
    return result;
  } catch (error) {
    logger.error("handleAnalyzeOnboarding: analysis failed", {error});
    await releaseAiQuota(uid, "onboardingAnalysis").catch((releaseError) =>
      logger.error("handleAnalyzeOnboarding: quota release failed",
        {releaseError}));
    return null;
  }
};

export const handleAnalyzeOnboarding = async (
  req: Request,
  res: Response,
) => {
  const {details} = analyzeOnboardingValidator.parse(req.body);
  const uid = req.user.uid;
  const answers = answersOf(details);
  const blueprint = baselineBlueprintOf(answers, await historyBodyOf(uid));
  const targets = nutritionTargetsOf(detailsWithBlueprint(answers, blueprint));
  const ranges = blueprintRangesOf(answers, targets);
  const result = await aiAnalysisOf(uid, answers, targets, blueprint);
  const analysis = result?.analysis ??
    fallbackOnboardingAnalysis(answers, targets);

  await blueprintDoc(uid).set({
    answersHash: answersHashOf(answers),
    blueprint,
    updatedAt: new Date().toISOString(),
  }).catch((error) =>
    logger.error("handleAnalyzeOnboarding: blueprint save failed", {error}));

  sendData(res, {...analysis, targets, blueprint, ranges});
};

export const handleOnboardingReply = async (req: Request, res: Response) => {
  const input = onboardingReplyValidator.parse(req.body);
  const uid = req.user.uid;
  await reserveAiQuota(uid, "onboardingReply", ONBOARDING_REPLY_DAILY_LIMIT);

  try {
    const result = await answerOnboardingReply(uid, input);
    await recordAiTokens(uid, "onboardingReply", result.usage).catch(
      (usageError) => logger.error(
        "handleOnboardingReply: token usage write failed", {usageError}));
    sendData(res, {reply: result.reply});
  } catch (error) {
    await releaseAiQuota(uid, "onboardingReply").catch((releaseError) =>
      logger.error("handleOnboardingReply: quota release failed",
        {releaseError}));
    throw toAiApiError(error, "handleOnboardingReply");
  }
};
