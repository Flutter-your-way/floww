import {logger} from "firebase-functions";
import {
  USER_COLLECTIONS,
  firestore,
  userCollection,
} from "../constants/collections";
import {
  FlowEntry,
  flowDocOf,
  flowwEntryOf,
  readDayActivity,
  sameFlowValues,
} from "./flow.score.helper";
import {calcLogOf} from "./floww.calc.log.helper";
import {resolveFloww} from "./floww.engine.helper";
import {readFlowwInputs} from "./floww.inputs.helper";
import {syncAutoHabits} from "./habit.source.helper";
import {refreshFlowStats} from "./stats.helper";
import {UserClock, clockOf, loadActiveUser} from "./user.clock.helper";

export const flowDoc = (uid: string, day: string) =>
  userCollection(uid, USER_COLLECTIONS.dailyFlow).doc(day);

export const recomputeDailyFlow = async (
  uid: string,
  day: string,
  restDaysOnly = false,
): Promise<{entry: FlowEntry; clock: UserClock} | null> =>
  firestore.runTransaction(async (transaction) => {
    const user = await loadActiveUser(uid, transaction);
    if (!user) return null;

    const clock = clockOf(user);
    const [activity, inputs] = await Promise.all([
      readDayActivity(transaction, uid, day, clock),
      readFlowwInputs(transaction, uid, day, clock, user),
    ]);
    const ref = flowDoc(uid, day);
    const stored = await transaction.get(ref);
    const resolved = resolveFloww(inputs);
    const entry = flowwEntryOf(day, activity, resolved, stored.data());

    const shouldWrite = stored.exists ?
      !sameFlowValues(stored.data(), entry) :
      restDaysOnly ?
        activity.isRestDay :
        entry.hasScore === true || entry.isActive;
    if (shouldWrite) {
      transaction.set(ref, flowDocOf(entry));
      transaction.set(
        userCollection(uid, USER_COLLECTIONS.calcLog).doc(),
        calcLogOf(inputs, resolved, new Date()),
      );
    }

    return {entry, clock};
  });

export interface SyncOptions {
  autoHabits?: boolean;
  restDaysOnly?: boolean;
}

export const syncActivityDays = async (
  uid: string,
  days: Iterable<string>,
  options: SyncOptions = {},
): Promise<void> => {
  let clock: UserClock | null = null;
  for (const day of new Set(days)) {
    try {
      if (options.autoHabits) await syncAutoHabits(uid, day);
      const result = await recomputeDailyFlow(
        uid,
        day,
        options.restDaysOnly ?? false,
      );
      if (result) clock = result.clock;
    } catch (error) {
      logger.error("syncActivityDays: day sync failed", {uid, day, error});
    }
  }

  if (!clock) return;
  try {
    await refreshFlowStats(uid, clock);
  } catch (error) {
    logger.error("syncActivityDays: stats refresh failed", {uid, error});
  }
};
