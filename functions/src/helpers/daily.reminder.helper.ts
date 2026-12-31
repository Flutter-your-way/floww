import {DocumentData} from "firebase-admin/firestore";
import {
  addDaysToKey,
  dayBoundsUtc,
  listOf,
  numberOf,
  recordOf,
} from "../common/utils";
import {
  USER_COLLECTIONS,
  onboardingDetailsCollection,
  userCollection,
} from "../constants/collections";
import {COMPLETED_STATUS} from "./flow.score.helper";
import {nutritionTargetsOf} from "./nutrition.goal.helper";

const WAVE_SENDER = "WAVE";
const ML_PER_LITER = 1000;
const TENTHS = 10;
const MINUTES_PER_HOUR = 60;

export type ReminderMessage = {title: string; body: string} | null;

export interface ReminderContext {
  uid: string;
  today: string;
  stats: DocumentData;
  offsetMinutes: number;
}

export const WATER_MINUTES = [12, 14, 16, 18, 20]
  .map((hour) => hour * MINUTES_PER_HOUR);
export const INSIGHT_MINUTE = 9 * MINUTES_PER_HOUR;

const EVENING_MINUTE = 17 * MINUTES_PER_HOUR;
const WORKOUT_MINUTE_BY_PREFERENCE: Record<string, number> = {
  Morning: 7 * MINUTES_PER_HOUR + 30,
  Afternoon: 13 * MINUTES_PER_HOUR,
  Evening: EVENING_MINUTE,
};
export const WORKOUT_MINUTES = Object.values(WORKOUT_MINUTE_BY_PREFERENCE);

export const workoutMinuteOf = (details: DocumentData | undefined): number => {
  const preferred =
    recordOf(details?.yogaDetails).preferredPracticeTime ||
    recordOf(details?.calisthenicsDetails).preferredWorkoutTime;
  return WORKOUT_MINUTE_BY_PREFERENCE[String(preferred)] ?? EVENING_MINUTE;
};

const litersOf = (ml: number): string =>
  `${Math.floor(ml / ML_PER_LITER * TENTHS) / TENTHS}L`;

export const waterMessageOf = (
  loggedMl: number,
  targetMl: number,
): ReminderMessage => {
  if (targetMl <= 0 || loggedMl >= targetMl) return null;
  const target = litersOf(targetMl);
  if (loggedMl <= 0) {
    return {
      title: "Water check",
      body: `Nothing logged yet today. Your goal is ${target}, so start ` +
        "with one glass.",
    };
  }
  const left = Math.ceil((targetMl - loggedMl) / ML_PER_LITER * TENTHS) /
    TENTHS;
  return {
    title: `${litersOf(loggedMl)} of water so far today`,
    body: `${left}L to go for your ${target} goal. Got a glass nearby?`,
  };
};

export const workoutMessageOf = (
  plan: DocumentData | undefined,
  isCompleted: boolean,
): ReminderMessage => {
  if (!plan || isCompleted || plan.rescheduledTo) return null;
  if (listOf(plan.exercises).length === 0) return null;
  const name = typeof plan.name === "string" && plan.name.trim().length > 0 ?
    plan.name.trim() :
    "Your workout";
  const minutes = Math.round(numberOf(plan.durationMinutes));
  return {
    title: `${name} is up today`,
    body: minutes > 0 ?
      `About ${minutes} minutes, whenever you're ready. Let's get it done.` :
      "It's ready whenever you are. Let's get it done.",
  };
};

const PILLAR_TIPS: Record<string, string> = {
  Body: "Go easier today and aim for an early night.",
  Fuel: "Start with a solid breakfast and log it.",
  Balance: "Tick off one habit early to get moving.",
};

export const insightMessageOf = (
  yesterday: DocumentData | undefined,
): ReminderMessage => {
  const score = Math.round(numberOf(yesterday?.score));
  if (score <= 0 || yesterday?.hasScore === false) return null;
  const pillars = [
    {name: "Body", value: yesterday?.body},
    {name: "Fuel", value: yesterday?.fuel},
    {name: "Balance", value: yesterday?.balance},
  ].filter((pillar): pillar is {name: string; value: number} =>
    typeof pillar.value === "number" && Number.isFinite(pillar.value));
  const lowest = pillars.sort((a, b) => a.value - b.value)[0];
  return {
    title: WAVE_SENDER,
    body: lowest ?
      `You scored ${score} yesterday. ${lowest.name} was lowest at ` +
        `${Math.round(lowest.value)}. ${PILLAR_TIPS[lowest.name]}` :
      `You scored ${score} yesterday. Let's build on it today.`,
  };
};

const detailsOf = async (uid: string): Promise<DocumentData | undefined> =>
  (await onboardingDetailsCollection.doc(uid).get()).data();

export const buildWaterReminder = async (
  {uid, today, offsetMinutes}: ReminderContext,
): Promise<ReminderMessage> => {
  const {start, end} = dayBoundsUtc(today, offsetMinutes);
  const [details, logs] = await Promise.all([
    detailsOf(uid),
    userCollection(uid, USER_COLLECTIONS.waterLogs)
      .where("loggedAt", ">=", start)
      .where("loggedAt", "<", end)
      .select("amountMl")
      .get(),
  ]);
  if (!details) return null;
  const loggedMl = logs.docs.reduce(
    (total, doc) => total + numberOf(doc.get("amountMl")),
    0,
  );
  return waterMessageOf(loggedMl, nutritionTargetsOf(details).waterMl);
};

export const buildWorkoutReminder = (minute: number) => async (
  {uid, today}: ReminderContext,
): Promise<ReminderMessage> => {
  if (workoutMinuteOf(await detailsOf(uid)) !== minute) return null;
  const [plan, sessions] = await Promise.all([
    userCollection(uid, USER_COLLECTIONS.workoutPlans).doc(today).get(),
    userCollection(uid, USER_COLLECTIONS.workoutSessions)
      .where("date", "==", today)
      .get(),
  ]);
  return workoutMessageOf(
    plan.data(),
    sessions.docs.some((doc) => doc.get("status") === COMPLETED_STATUS),
  );
};

export const buildInsightReminder = async (
  {uid, today}: ReminderContext,
): Promise<ReminderMessage> => insightMessageOf(
  (await userCollection(uid, USER_COLLECTIONS.dailyFlow)
    .doc(addDaysToKey(today, -1))
    .get()).data(),
);
