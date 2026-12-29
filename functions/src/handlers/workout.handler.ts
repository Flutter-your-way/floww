import {Request, Response} from "express";
import {logger} from "firebase-functions";
import {DocumentData, FieldValue, Transaction} from "firebase-admin/firestore";
import {ApiError, sendData} from "../common/api.error";
import {dayBoundsUtc, numberOf, recordOf} from "../common/utils";
import {WORKOUT_PLAN_DAILY_LIMIT} from "../constants/ai.constants";
import {
  USER_COLLECTIONS,
  WORKOUT_STATE_DOC,
  firestore,
  onboardingDetailsCollection,
  userCollection,
} from "../constants/collections";
import {GeneratedProgram, PlannedDay} from "../models/workout.plan.model";
import {
  recordAiTokens,
  releaseAiQuota,
  reserveAiQuota,
} from "../helpers/usage.helper";
import {
  aiProgramOf,
  draftOf,
  generateAiPlan,
  hasUsableDraft,
  standardProgramOf,
} from "../helpers/workout.plan.helper";
import {
  CatalogExercise,
  PlanProfile,
  allowedExercisesOf,
  catalogExerciseOf,
  planProfileOf,
} from "../helpers/workout.plan.profile.helper";
import {
  planChangesOf,
  withPlanChanges,
} from "../helpers/workout.plan.request.helper";
import {COMPLETED_STATUS} from "../helpers/flow.score.helper";
import {flowDoc, recomputeDailyFlow} from "../helpers/flow.sync.helper";
import {syncAutoHabits} from "../helpers/habit.source.helper";
import {UserClock, clockOf, loadActiveUser} from "../helpers/user.clock.helper";
import {
  FALLBACK_BODY_WEIGHT_KG,
  METRICS_VERSION,
  bestsOf,
  caloriesOf,
  creditedSetsOf,
  entriesOf,
  effortEntriesOf,
  muscleActivationOf,
  personalRecordsOf,
  plannedSetsOf,
  totalsOf,
  trainingEffectOf,
} from "../helpers/workout.metrics.helper";
import {
  completeWorkoutValidator,
  generateWorkoutPlanValidator,
  unlogWorkoutValidator,
} from "../validators/workout.validator";
import {GYM_EXERCISE_PREFIX} from "../constants/gym.constants";

const HISTORY_LIMIT = 60;

const sessionsOf = (uid: string) =>
  userCollection(uid, USER_COLLECTIONS.workoutSessions);

const planDoc = (uid: string, day: string) =>
  userCollection(uid, USER_COLLECTIONS.workoutPlans).doc(day);

const MANUAL_SOURCE = "manual";

const planDayOf = (session: DocumentData): string =>
  typeof session.planDate === "string" ? session.planDate : session.date;

const requireUser = async (
  uid: string,
  transaction: Transaction,
): Promise<UserClock> => {
  const user = await loadActiveUser(uid, transaction);
  if (!user) throw new ApiError("UNAUTHORIZED", "Please sign in again.");
  return clockOf(user);
};

const requireSession = async (
  uid: string,
  sessionId: string,
  transaction: Transaction,
): Promise<DocumentData> => {
  const snapshot = await transaction.get(sessionsOf(uid).doc(sessionId));
  const data = snapshot.data();
  if (!data || typeof data.date !== "string") {
    throw new ApiError("NOT_FOUND", "This workout no longer exists.");
  }
  return data;
};

const bodyWeightOf = async (
  uid: string,
  transaction: Transaction,
  before: string,
): Promise<number> => {
  const latest = await transaction.get(
    userCollection(uid, USER_COLLECTIONS.weightLogs)
      .where("loggedAt", "<", before)
      .orderBy("loggedAt", "desc")
      .limit(1),
  );
  const logged = numberOf(latest.docs[0]?.get("weightKg"));
  if (logged > 0) return logged;

  const details = await transaction.get(onboardingDetailsCollection.doc(uid));
  const profileWeight = numberOf(recordOf(details.get("profile")).weightKg);
  return profileWeight > 0 ? profileWeight : FALLBACK_BODY_WEIGHT_KG;
};

export const handleCompleteWorkout = async (req: Request, res: Response) => {
  const body = completeWorkoutValidator.parse(req.body);
  const uid = req.user.uid;

  const result = await firestore.runTransaction(async (transaction) => {
    const clock = await requireUser(uid, transaction);
    const session = await requireSession(uid, body.sessionId, transaction);
    const day: string = session.date;
    const endOfToday = dayBoundsUtc(clock.today, clock.offsetMinutes).end;

    const [history, bodyWeightKg, plan, storedFlow] =
      await Promise.all([
        transaction.get(
          sessionsOf(uid)
            .where("startedAt", "<", endOfToday)
            .orderBy("startedAt", "desc")
            .limit(HISTORY_LIMIT),
        ),
        bodyWeightOf(uid, transaction, endOfToday),
        transaction.get(planDoc(uid, planDayOf(session))),
        transaction.get(flowDoc(uid, day)),
      ]);

    const entries = entriesOf(body.exercises);
    const totals = totalsOf(entries);
    const plannedSets = plannedSetsOf(entries);
    const creditedSets = creditedSetsOf(entries);
    const previous = history.docs
      .filter((doc) =>
        doc.id !== body.sessionId && doc.get("status") === COMPLETED_STATUS)
      .map((doc) => doc.data());
    const effort = effortEntriesOf(entries);
    const effect = trainingEffectOf(totalsOf(effort), body.durationSeconds);

    const flowScore = numberOf(storedFlow.get("score"));
    const flowHadScore = storedFlow.get("hasScore") !== false &&
      storedFlow.exists;

    const heartRate = body.heartRate;
    const payload: DocumentData = {
      status: COMPLETED_STATUS,
      completedAt: new Date().toISOString(),
      durationSeconds: body.durationSeconds,
      isTimerPaused: true,
      restEndsAt: null,
      restRemainingSeconds: 0,
      currentEntryId: null,
      exercises: body.exercises,
      volumeKg: totals.volumeKg,
      totalSets: totals.totalSets,
      plannedSets,
      creditedSets,
      totalReps: totals.totalReps,
      exerciseCount: totals.exerciseCount,
      caloriesKcal: caloriesOf(totals, body.durationSeconds, bodyWeightKg),
      trainingEffect: effect,
      muscleActivation: muscleActivationOf(effort),
      metricsVersion: METRICS_VERSION,
      personalRecords: personalRecordsOf(entries, bestsOf(previous)),
      flowPoints: 0,
      flowScoreBefore: flowScore,
      flowScoreAfter: flowScore,
      heartRateSamples: heartRate?.samples ?? [],
      ...(heartRate?.average ? {averageHeartRate: heartRate.average} : {}),
      ...(heartRate?.peak ? {peakHeartRate: heartRate.peak} : {}),
    };

    transaction.set(sessionsOf(uid).doc(body.sessionId), payload,
      {merge: true});
    if (plan.exists && session.source !== MANUAL_SOURCE) {
      transaction.update(plan.ref, {sessionId: body.sessionId});
    }

    return {
      session: {...session, ...payload, id: body.sessionId} as DocumentData,
      flowScoreBefore: flowScore,
      flowScoreAfter: flowScore,
      flowHadScore,
      flowHasScore: flowHadScore,
      day,
    };
  });

  const {day, ...response} = result;
  try {
    await syncAutoHabits(uid, day);
    const fresh = await recomputeDailyFlow(uid, day);
    if (fresh) {
      const after = fresh.entry.score;
      const points = after - response.flowScoreBefore;
      response.flowScoreAfter = after;
      response.flowHasScore = fresh.entry.hasScore === true;
      response.session = {
        ...response.session,
        flowScoreAfter: after,
        flowPoints: points,
      };
      await sessionsOf(uid).doc(body.sessionId).set(
        {flowScoreAfter: after, flowPoints: points},
        {merge: true},
      );
    }
  } catch (error) {
    logger.error("completeWorkout: flow recompute failed", {uid, error});
  }

  sendData(res, response);
};

export const handleUnlogWorkout = async (req: Request, res: Response) => {
  const body = unlogWorkoutValidator.parse(req.body);
  const uid = req.user.uid;

  await firestore.runTransaction(async (transaction) => {
    await requireUser(uid, transaction);
    const session = await requireSession(uid, body.sessionId, transaction);
    const plan = await transaction.get(planDoc(uid, planDayOf(session)));

    transaction.delete(sessionsOf(uid).doc(body.sessionId));
    if (plan.exists && plan.get("sessionId") === body.sessionId) {
      transaction.update(plan.ref, {sessionId: FieldValue.delete()});
    }
  });

  sendData(res, {unlogged: true});
};

const workoutStateDoc = (uid: string) =>
  userCollection(uid, USER_COLLECTIONS.workoutState).doc(WORKOUT_STATE_DOC);

const loadCatalog = async (uid: string): Promise<CatalogExercise[]> => {
  const snapshot = await userCollection(uid, USER_COLLECTIONS.workoutExercises)
    .get();
  return snapshot.docs
    .map((doc) => catalogExerciseOf(doc.data()))
    .filter((exercise): exercise is CatalogExercise => exercise !== null);
};

const aiProgramFor = async (
  uid: string,
  profile: PlanProfile,
  allowed: CatalogExercise[],
  draft: PlannedDay[],
): Promise<GeneratedProgram | null> => {
  try {
    await reserveAiQuota(uid, "workoutPlan", WORKOUT_PLAN_DAILY_LIMIT);
  } catch (error) {
    logger.warn("handleGenerateWorkoutPlan: quota unavailable", {error});
    return null;
  }
  try {
    const result = await generateAiPlan(profile, allowed, draft);
    await recordAiTokens(uid, "workoutPlan", result.usage).catch(
      (usageError) => logger.error(
        "handleGenerateWorkoutPlan: token usage write failed", {usageError}));
    return aiProgramOf(profile, draft, result.output, allowed);
  } catch (error) {
    logger.error("handleGenerateWorkoutPlan: AI plan failed", {error});
    await releaseAiQuota(uid, "workoutPlan").catch((releaseError) =>
      logger.error("handleGenerateWorkoutPlan: quota release failed",
        {releaseError}));
    return null;
  }
};

export const handleGenerateWorkoutPlan = async (
  req: Request,
  res: Response,
) => {
  const {useAi = true, preview = false, request} =
    generateWorkoutPlanValidator.parse(req.body ?? {});
  const uid = req.user.uid;

  const [user, details, catalog] = await Promise.all([
    loadActiveUser(uid),
    onboardingDetailsCollection.doc(uid).get(),
    loadCatalog(uid),
  ]);
  if (!user) throw new ApiError("UNAUTHORIZED", "Please sign in again.");
  const saved = details.data();
  if (!saved) {
    throw new ApiError("INVALID_REQUEST", "Finish onboarding first.");
  }
  const changes = request ? planChangesOf(saved, request) : {};
  const answers = withPlanChanges(saved, changes);
  if (recordOf(answers.trainingSetup).coachLed === true) {
    throw new ApiError(
      "INVALID_REQUEST",
      "You run your own program. Log your sessions and WAVE tracks them.",
    );
  }

  const placed = planProfileOf(answers);
  const hasGymLibrary = catalog.some((exercise) =>
    exercise.id.startsWith(GYM_EXERCISE_PREFIX));
  const profile = placed.gymLevel && !hasGymLibrary ?
    {...placed, gymLevel: "" as const, gymProgramId: ""} :
    placed;
  const allowed = allowedExercisesOf(catalog, profile, answers);
  const draft = draftOf(profile, profile.gymLevel ? catalog : allowed);
  if (!hasUsableDraft(draft)) {
    throw new ApiError(
      "INVALID_REQUEST",
      "Your exercise library is still syncing. Try again in a moment.",
    );
  }

  const usesCourse = profile.trainingType === "Yoga" ||
    profile.calLevel > 0 ||
    profile.gymLevel !== "";
  const program = (useAi && !usesCourse ?
    await aiProgramFor(uid, profile, allowed, draft) :
    null) ?? standardProgramOf(profile, draft);

  if (preview) {
    sendData(res, {program, changes});
    return;
  }

  const batch = firestore.batch();
  batch.set(
    userCollection(uid, USER_COLLECTIONS.workoutPrograms).doc(program.id),
    program,
  );
  batch.set(workoutStateDoc(uid), {
    generatedProgramId: program.id,
    planGeneratedAt: program.generatedAt,
  }, {merge: true});
  await batch.commit();

  sendData(res, {program, changes});
};
