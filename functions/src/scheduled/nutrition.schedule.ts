import {logger} from "firebase-functions";
import {onSchedule} from "firebase-functions/scheduler";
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
  usersCollection,
} from "../constants/collections";
import {
  nutritionAdaptOf,
  reviewNutrition,
  WeightPoint,
} from "../helpers/nutrition.adapt.helper";
import {energyProfileOf} from "../helpers/nutrition.goal.helper";
import {
  holdInApp,
  offsetsAtLocalTime,
} from "../helpers/notification.helper";
import {isActiveUser, offsetOf} from "../helpers/user.clock.helper";

const REVIEW_MINUTE = 3 * 60;
const WINDOW_MINUTES = 30;
const MAX_OFFSETS_PER_QUERY = 30;
const HISTORY_DAYS = 21;
const RECOVERY_DAYS = 7;
const LOW_RECOVERY = 45;
const WAVE_TITLE = "WAVE";

export const reviewUserNutrition = async (
  uid: string,
  offsetMinutes: number,
  now: Date,
): Promise<boolean> => {
  const detailsRef = onboardingDetailsCollection.doc(uid);
  const details = (await detailsRef.get()).data();
  if (!details) return false;
  const energy = energyProfileOf(details, now);
  if (!energy) return false;

  const today = dayKeyAt(now, offsetMinutes);
  const from = addDaysToKey(today, -(HISTORY_DAYS - 1));
  const start = dayBoundsUtc(from, offsetMinutes).start;
  const end = dayBoundsUtc(today, offsetMinutes).end;
  const [foods, weights, flows] = await Promise.all([
    userCollection(uid, USER_COLLECTIONS.foodLogs)
      .where("loggedAt", ">=", start)
      .where("loggedAt", "<", end)
      .select("loggedAt", "nutrition.macros")
      .get(),
    userCollection(uid, USER_COLLECTIONS.weightLogs)
      .where("loggedAt", ">=", start)
      .where("loggedAt", "<", end)
      .select("loggedAt", "weightKg")
      .get(),
    userCollection(uid, USER_COLLECTIONS.dailyFlow)
      .where("date", ">", addDaysToKey(today, -RECOVERY_DAYS))
      .where("date", "<=", today)
      .get(),
  ]);

  const intake: Record<string, number> = {};
  for (const doc of foods.docs) {
    const day = dayKeyOfIso(doc.get("loggedAt"), offsetMinutes);
    if (!day) continue;
    const macros = recordOf(recordOf(doc.get("nutrition")).macros);
    intake[day] = (intake[day] ?? 0) + numberOf(macros.calories);
  }
  const points: WeightPoint[] = [];
  for (const doc of weights.docs) {
    const day = dayKeyOfIso(doc.get("loggedAt"), offsetMinutes);
    const kg = numberOf(doc.get("weightKg"));
    if (day && kg > 0) points.push({date: day, kg});
  }
  const lowRecoveryDays = flows.docs.filter((doc) => {
    const body = doc.get("body");
    return typeof body === "number" && body < LOW_RECOVERY;
  }).length;

  const review = reviewNutrition({
    today,
    intake,
    weights: points,
    lowRecoveryDays,
    floor: energy.floor,
    maintenance: energy.maintenance,
    inDeficit: energy.inDeficit,
    adapt: nutritionAdaptOf(details),
  });
  if (review.changed) {
    await detailsRef.update({
      nutritionAdapt: review.adapt,
      updatedAt: now.toISOString(),
    });
  }
  for (const message of review.messages) {
    await holdInApp(uid, WAVE_TITLE, message, now);
  }
  return review.changed;
};

export const reviewNutritionTargets = onSchedule(
  {schedule: "0,30 * * * *", timeZone: "UTC", timeoutSeconds: 540},
  async () => {
    const now = new Date();
    const offsets = offsetsAtLocalTime(now, REVIEW_MINUTE, WINDOW_MINUTES);
    let changed = 0;
    for (let index = 0; index < offsets.length;
      index += MAX_OFFSETS_PER_QUERY) {
      const users = await usersCollection
        .where("utcOffsetMinutes", "in",
          offsets.slice(index, index + MAX_OFFSETS_PER_QUERY))
        .get();
      for (const doc of users.docs) {
        if (!isActiveUser(doc.data())) continue;
        try {
          if (await reviewUserNutrition(doc.id, offsetOf(doc.data()), now)) {
            changed++;
          }
        } catch (error) {
          logger.error("reviewNutritionTargets: user failed",
            {uid: doc.id, error});
        }
      }
    }
    logger.info("reviewNutritionTargets: done", {changed});
  },
);
