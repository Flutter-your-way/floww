import {DocumentData, Transaction} from "firebase-admin/firestore";
import {dayBoundsUtc, numberOf, startOfWeekKey} from "../common/utils";
import {USER_COLLECTIONS, userCollection} from "../constants/collections";
import {
  HabitLogsByDay,
  completionOf,
  definitionOf,
  entriesOf,
  habitsForDay,
  isLimitEntry,
  progressOf,
} from "./habit.day.helper";
import {readRestDay} from "./flow.rest.helper";
import {UserClock} from "./user.clock.helper";
import {FlowState, FlowwDay, RULES} from "./floww.engine.helper";
import {
  creditedSetsOf,
  entriesOf as workoutEntriesOf,
  plannedSetsOf,
} from "./workout.metrics.helper";

export const COMPLETED_STATUS = "completed";

export interface FlowEntry {
  date: string;
  score: number;
  workoutScore: number;
  habitScore: number;
  nutritionScore: number;
  readinessScore: number;
  isActive: boolean;
  isRestDay: boolean;
  version?: number;
  body?: number | null;
  fuel?: number | null;
  balance?: number | null;
  strainDebit?: number;
  state?: FlowState;
  wakeState?: FlowState | null;
  confidence?: string;
  hasScore?: boolean;
  caps?: string[];
}

export const flowwEntryOf = (
  date: string,
  activity: DayActivity,
  day: FlowwDay,
  stored: DocumentData | undefined,
): FlowEntry => {
  const storedWake = stored?.wakeState;
  const wakeState: FlowState | null =
    storedWake === "flow" || storedWake === "steady" ||
      storedWake === "restore" ?
      storedWake :
      day.body.score !== null ? day.state : null;
  return {
    date,
    score: day.score ?? 0,
    workoutScore: 0,
    habitScore: 0,
    nutritionScore: 0,
    readinessScore: day.body.score ?? 0,
    isActive: activity.sessionIds.length > 0 || activity.mealCount > 0 ||
      activity.habitEngaged,
    isRestDay: activity.isRestDay,
    version: RULES.version,
    body: day.body.score,
    fuel: day.fuel,
    balance: day.balance,
    strainDebit: day.strainDebit,
    state: day.state,
    wakeState,
    confidence: day.confidence,
    hasScore: day.score !== null,
    caps: day.caps,
  };
};

export interface DayActivity {
  workoutSets: number;
  workoutPlannedSets: number;
  workoutCreditedSets: number;
  isRestDay: boolean;
  habitCompletion: number;
  habitEngaged: boolean;
  mealCount: number;
  waterMl: number;
  sessionIds: string[];
}

export const sessionPlannedSetsOf = (session: DocumentData): number => {
  const stored = numberOf(session.plannedSets);
  if (stored > 0) return stored;
  return plannedSetsOf(workoutEntriesOf(session.exercises));
};

export const sessionCreditedSetsOf = (session: DocumentData): number => {
  const entries = workoutEntriesOf(session.exercises);
  if (entries.length > 0) return creditedSetsOf(entries);
  const stored = session.creditedSets;
  if (typeof stored === "number" && Number.isFinite(stored)) {
    return Math.max(0, stored);
  }
  const planned = sessionPlannedSetsOf(session);
  const logged = numberOf(session.totalSets);
  return planned > 0 ? Math.min(logged, planned) : logged;
};

export const sameFlowValues = (
  stored: DocumentData | undefined,
  entry: FlowEntry,
): boolean =>
  stored !== undefined &&
  numberOf(stored.score) === entry.score &&
  numberOf(stored.workoutScore) === entry.workoutScore &&
  numberOf(stored.habitScore) === entry.habitScore &&
  numberOf(stored.nutritionScore) === entry.nutritionScore &&
  numberOf(stored.readinessScore) === entry.readinessScore &&
  stored.isActive === entry.isActive &&
  stored.isRestDay === entry.isRestDay &&
  numberOf(stored.version, 1) === (entry.version ?? 1) &&
  (stored.body ?? null) === (entry.body ?? null) &&
  (stored.fuel ?? null) === (entry.fuel ?? null) &&
  (stored.balance ?? null) === (entry.balance ?? null) &&
  numberOf(stored.strainDebit) === (entry.strainDebit ?? 0) &&
  (stored.state ?? null) === (entry.state ?? null) &&
  (stored.wakeState ?? null) === (entry.wakeState ?? null) &&
  (stored.confidence ?? null) === (entry.confidence ?? null) &&
  (stored.hasScore ?? true) === (entry.hasScore ?? true) &&
  JSON.stringify(stored.caps ?? []) === JSON.stringify(entry.caps ?? []);

export const flowDocOf = (entry: FlowEntry): DocumentData => ({
  ...entry,
  updatedAt: new Date().toISOString(),
});

export const loadHabitLogs = async (
  transaction: Transaction,
  uid: string,
  from: string,
  to: string,
): Promise<HabitLogsByDay> => {
  const snapshot = await transaction.get(
    userCollection(uid, USER_COLLECTIONS.habitLogs)
      .where("date", ">=", from)
      .where("date", "<=", to),
  );
  const logs: HabitLogsByDay = new Map();
  for (const doc of snapshot.docs) {
    const date = doc.get("date");
    if (typeof date === "string") logs.set(date, entriesOf(doc.data()));
  }
  return logs;
};

export const loadHabitDefinitions = async (
  transaction: Transaction,
  uid: string,
  clock: UserClock,
) => {
  const snapshot = await transaction.get(
    userCollection(uid, USER_COLLECTIONS.habits),
  );
  return snapshot.docs
    .map((doc) => definitionOf(doc.data(), clock.offsetMinutes))
    .filter((item) => item !== null);
};

export const readDayActivity = async (
  transaction: Transaction,
  uid: string,
  day: string,
  clock: UserClock,
): Promise<DayActivity> => {
  const {start, end} = dayBoundsUtc(day, clock.offsetMinutes);

  const [sessions, foods, waters, definitions, logs, isRestDay] =
    await Promise.all([
      transaction.get(
        userCollection(uid, USER_COLLECTIONS.workoutSessions)
          .where("date", "==", day),
      ),
      transaction.get(
        userCollection(uid, USER_COLLECTIONS.foodLogs)
          .where("loggedAt", ">=", start)
          .where("loggedAt", "<", end),
      ),
      transaction.get(
        userCollection(uid, USER_COLLECTIONS.waterLogs)
          .where("loggedAt", ">=", start)
          .where("loggedAt", "<", end),
      ),
      loadHabitDefinitions(transaction, uid, clock),
      loadHabitLogs(transaction, uid, startOfWeekKey(day), day),
      readRestDay(transaction, uid, day, clock),
    ]);

  const completed = sessions.docs.filter(
    (doc) => doc.get("status") === COMPLETED_STATUS,
  );
  const habits = habitsForDay(definitions, logs, day, clock.today);

  return {
    workoutSets: completed.reduce(
      (total, doc) => total + numberOf(doc.get("totalSets")),
      0,
    ),
    workoutPlannedSets: completed.reduce(
      (total, doc) => total + sessionPlannedSetsOf(doc.data()),
      0,
    ),
    workoutCreditedSets: completed.reduce(
      (total, doc) => total + sessionCreditedSetsOf(doc.data()),
      0,
    ),
    isRestDay,
    habitCompletion: completionOf(habits),
    habitEngaged: habits.some((entry) =>
      entry.due && !isLimitEntry(entry) && progressOf(entry) > 0),
    mealCount: foods.size,
    waterMl: waters.docs.reduce(
      (total, doc) => total + numberOf(doc.get("amountMl")),
      0,
    ),
    sessionIds: completed.map((doc) => doc.id),
  };
};
