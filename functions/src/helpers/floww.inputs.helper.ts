import {DocumentData, Timestamp, Transaction} from "firebase-admin/firestore";
import {
  addDaysToKey,
  dayBoundsUtc,
  dayKeyAt,
  dayKeyOfIso,
  numberOf,
  recordOf,
} from "../common/utils";
import {
  USER_COLLECTIONS,
  onboardingDetailsCollection,
  userCollection,
} from "../constants/collections";
import {
  CheckIn,
  FlowState,
  FlowwInputs,
  FoodDay,
  HealthDay,
  Illness,
  OutsideActivity,
  RULES,
  SessionLoad,
} from "./floww.engine.helper";
import {nutritionTargetsOf} from "./nutrition.goal.helper";
import {UserClock} from "./user.clock.helper";
import {
  COMPLETED_STATUS,
  sessionCreditedSetsOf,
  sessionPlannedSetsOf,
} from "./flow.score.helper";

const SECONDS_PER_MINUTE = 60;
const DAYS_PER_WEEK = 7;
const CHECK_IN_ITEMS = [
  "sleepHours", "sleepQuality", "energy", "soreness", "stress",
] as const;
const ILLNESS: Illness[] = ["none", "aboveNeck", "belowNeck"];
const OUTSIDE: OutsideActivity[] = ["none", "some", "fullSession"];
const STATES: FlowState[] = ["flow", "steady", "restore"];
const TRAINING_SECTIONS: Record<string, string> = {
  Gym: "gymDetails",
  Calisthenics: "calisthenicsDetails",
  Yoga: "yogaDetails",
};

const itemOf = (value: unknown): number | undefined => {
  if (typeof value !== "number" || !Number.isFinite(value)) return undefined;
  const item = Math.round(value);
  return item < 1 || item > 5 ? undefined : item;
};

export const checkInOf = (value: unknown): CheckIn | null => {
  if (value === null || typeof value !== "object") return null;
  const data = recordOf(value);
  const checkIn: CheckIn = {
    illness: ILLNESS.includes(data.illness as Illness) ?
      data.illness as Illness :
      "none",
  };
  for (const key of CHECK_IN_ITEMS) {
    const item = itemOf(data[key]);
    if (item !== undefined) checkIn[key] = item;
  }
  if (OUTSIDE.includes(data.outsideActivity as OutsideActivity)) {
    checkIn.outsideActivity = data.outsideActivity as OutsideActivity;
  }
  return checkIn;
};

const nullablePositive = (value: unknown): number | null => {
  const number = numberOf(value);
  return number > 0 ? number : null;
};

export const healthDayOf = (data: DocumentData): HealthDay | null => {
  const date = data.date;
  if (typeof date !== "string") return null;
  const syncedAtMs = typeof data.syncedAt === "string" ?
    Date.parse(data.syncedAt) :
    NaN;
  if (Number.isNaN(syncedAtMs)) return null;
  const steps = numberOf(data.steps);
  const sleepMinutes = numberOf(data.sleepMinutes);
  const hrvMs = nullablePositive(data.hrvMs);
  const restingHeartRate = nullablePositive(data.restingHeartRate);
  return {
    date,
    steps,
    sleepMinutes,
    hrvMs,
    restingHeartRate,
    workoutMinutes: numberOf(data.workoutMinutes),
    workoutTrimp: nullablePositive(data.workoutTrimp),
    syncedAtMs,
    hasData: steps > 0 || numberOf(data.activeCaloriesKcal) > 0 ||
      sleepMinutes > 0 || numberOf(data.workoutCount) > 0 ||
      hrvMs !== null || restingHeartRate !== null,
    checkIn: checkInOf(data.checkIn),
  };
};

const stateOf = (value: unknown): FlowState | null =>
  STATES.includes(value as FlowState) ? value as FlowState : null;

const dayKeyOfValue = (
  value: unknown,
  offsetMinutes: number,
): string | null => {
  if (typeof value === "string") return dayKeyOfIso(value, offsetMinutes);
  if (value instanceof Timestamp) {
    return dayKeyAt(value.toDate(), offsetMinutes);
  }
  return null;
};

const trainingDaysOf = (details: DocumentData): number | null => {
  const type = recordOf(details.trainingSetup).trainingType;
  const section = typeof type === "string" ? TRAINING_SECTIONS[type] : null;
  if (!section) return null;
  const data = recordOf(details[section]);
  const days = data.trainingDays ?? data.practiceDays;
  return Array.isArray(days) && days.length > 0 ? days.length : null;
};

export const readFlowwInputs = async (
  transaction: Transaction,
  uid: string,
  day: string,
  clock: UserClock,
  user: DocumentData,
): Promise<FlowwInputs> => {
  const healthFrom = addDaysToKey(day, -(RULES.hrvBaseline - 1));
  const foodFrom = addDaysToKey(day, -(RULES.foodWindow - 1));
  const sessionFrom = addDaysToKey(day, -RULES.loadWindow);
  const flowFrom = addDaysToKey(day, -RULES.restoreStreakDays);
  const foodBounds = {
    start: dayBoundsUtc(foodFrom, clock.offsetMinutes).start,
    end: dayBoundsUtc(day, clock.offsetMinutes).end,
  };
  const dayBounds = dayBoundsUtc(day, clock.offsetMinutes);

  const [details, health, foods, waters, sessions, flows, plan] =
    await Promise.all([
      transaction.get(onboardingDetailsCollection.doc(uid)),
      transaction.get(userCollection(uid, USER_COLLECTIONS.healthLogs)
        .where("date", ">=", healthFrom)
        .where("date", "<=", day)),
      transaction.get(userCollection(uid, USER_COLLECTIONS.foodLogs)
        .where("loggedAt", ">=", foodBounds.start)
        .where("loggedAt", "<", foodBounds.end)),
      transaction.get(userCollection(uid, USER_COLLECTIONS.waterLogs)
        .where("loggedAt", ">=", dayBounds.start)
        .where("loggedAt", "<", dayBounds.end)),
      transaction.get(userCollection(uid, USER_COLLECTIONS.workoutSessions)
        .where("date", ">=", sessionFrom)
        .where("date", "<=", day)),
      transaction.get(userCollection(uid, USER_COLLECTIONS.dailyFlow)
        .where("date", ">=", flowFrom)
        .where("date", "<=", day)),
      transaction.get(userCollection(uid, USER_COLLECTIONS.workoutPlans)
        .doc(day)),
    ]);

  const detailsData = details.data() ?? {};
  const targets = nutritionTargetsOf(detailsData);
  const targetsPermissions = recordOf(detailsData.targetsPermissions);

  const foodByDay = new Map<string, FoodDay>();
  for (const doc of foods.docs) {
    const key = dayKeyOfIso(doc.get("loggedAt"), clock.offsetMinutes);
    if (!key) continue;
    const macros = recordOf(recordOf(doc.get("nutrition")).macros);
    const current = foodByDay.get(key) ??
      {date: key, calories: 0, proteinG: 0, mealCount: 0, qualityTotal: 0};
    current.calories += numberOf(macros.calories);
    current.proteinG += numberOf(macros.proteinG);
    current.qualityTotal += numberOf(doc.get("healthScore"));
    current.mealCount++;
    foodByDay.set(key, current);
  }

  const loads: SessionLoad[] = sessions.docs
    .filter((doc) => doc.get("status") === COMPLETED_STATUS)
    .map((doc) => {
      const data = doc.data();
      const planned = sessionPlannedSetsOf(data);
      return {
        date: data.date as string,
        minutes: numberOf(data.durationSeconds) / SECONDS_PER_MINUTE,
        creditShare: planned > 0 ?
          Math.min(Math.max(sessionCreditedSetsOf(data) / planned, 0), 1) :
          1,
        rpe: nullablePositive(data.rpe),
      };
    })
    .filter((load) => typeof load.date === "string");

  const flowByDay = new Map<string, DocumentData>();
  for (const doc of flows.docs) flowByDay.set(doc.get("date"), doc.data());
  const recentStates: FlowState[] = [];
  for (let offset = 1; offset <= RULES.restoreStreakDays; offset++) {
    const state = stateOf(flowByDay.get(addDaysToKey(day, -offset))?.state);
    if (!state) break;
    recentStates.push(state);
  }

  const plannedMinutes = nullablePositive(plan.get("durationMinutes"));
  const trainingDays = trainingDaysOf(detailsData);

  return {
    today: day,
    nowMs: Date.now(),
    health: health.docs
      .map((doc) => healthDayOf(doc.data()))
      .filter((log): log is HealthDay => log !== null),
    foodDays: [...foodByDay.values()],
    waterMl: waters.docs.reduce(
      (total, doc) => total + numberOf(doc.get("amountMl")), 0),
    calorieTarget: targets.calories,
    proteinTarget: targets.proteinG,
    waterTargetMl: targets.waterMl,
    sleepNeedHours: nullablePositive(targetsPermissions.sleepTargetHours),
    stepsTarget: nullablePositive(targetsPermissions.stepsTarget),
    sessions: loads,
    plannedMinutes,
    planDailyLoad: trainingDays === null ?
      null :
      trainingDays * (plannedMinutes ?? RULES.defaultPlannedMinutes) *
        RULES.effort / DAYS_PER_WEEK,
    memberSince: dayKeyOfValue(user.createdAt, clock.offsetMinutes),
    recentStates,
    wakeState: stateOf(flowByDay.get(day)?.wakeState),
  };
};
