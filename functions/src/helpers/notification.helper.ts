import {DocumentData, FieldValue} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {logger} from "firebase-functions";
import {dayKeyAt, listOf, numberOf, recordOf} from "../common/utils";
import {
  SETTINGS_DOC,
  USER_COLLECTIONS,
  firestore,
  userCollection,
  usersCollection,
} from "../constants/collections";
import {offsetOf} from "./user.clock.helper";

export const MAX_PUSHES_PER_DAY = 2;
const HELD_MESSAGE_KIND = "dailyBrief";

export const hasPushSlot = (sentToday: number): boolean =>
  sentToday < MAX_PUSHES_PER_DAY;

const claimPushSlot = async (uid: string, now: Date): Promise<boolean> =>
  firestore.runTransaction(async (transaction) => {
    const user = await transaction.get(usersCollection.doc(uid));
    const day = dayKeyAt(now, offsetOf(user.data()));
    const ref = userCollection(uid, USER_COLLECTIONS.pushLog).doc(day);
    const log = await transaction.get(ref);
    const sent = numberOf(log.get("count"));
    if (!hasPushSlot(sent)) return false;
    transaction.set(ref, {count: sent + 1, day}, {merge: true});
    return true;
  });

export const holdInApp = async (
  uid: string,
  title: string,
  body: string,
  now: Date,
): Promise<void> => {
  const ref = userCollection(uid, USER_COLLECTIONS.waveMessages).doc();
  await ref.set({
    id: ref.id,
    kind: HELD_MESSAGE_KIND,
    createdAt: now.toISOString(),
    title,
    text: body,
  });
};

const MINUTES_PER_DAY = 24 * 60;
const OFFSET_STEP_MINUTES = 15;
const MIN_OFFSET_MINUTES = -12 * 60;
const MAX_OFFSET_MINUTES = 14 * 60;
const STALE_TOKEN_CODES = [
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
];

export type NotificationId =
  | "streak_alerts"
  | "weekly_summary"
  | "workout_reminder"
  | "water_reminder"
  | "wave_insights";

const UNCAPPED: readonly NotificationId[] = [
  "workout_reminder",
  "water_reminder",
];

export const usesPushSlot = (id: NotificationId): boolean =>
  !UNCAPPED.includes(id);

const DEFAULT_ENABLED: Record<NotificationId | "master", boolean> = {
  master: true,
  streak_alerts: false,
  weekly_summary: true,
  workout_reminder: true,
  water_reminder: true,
  wave_insights: true,
};

export const offsetsAtLocalTime = (
  now: Date,
  localMinute: number,
  windowMinutes: number,
): number[] => {
  const utcMinute = now.getUTCHours() * 60 + now.getUTCMinutes();
  const offsets: number[] = [];
  for (let offset = MIN_OFFSET_MINUTES; offset <= MAX_OFFSET_MINUTES;
    offset += OFFSET_STEP_MINUTES) {
    const local = ((utcMinute + offset) % MINUTES_PER_DAY + MINUTES_PER_DAY) %
      MINUTES_PER_DAY;
    if (local >= localMinute && local < localMinute + windowMinutes) {
      offsets.push(offset);
    }
  }
  return offsets;
};

export const isNotificationEnabled = async (
  uid: string,
  id: NotificationId,
): Promise<boolean> => {
  const settings = await userCollection(uid, USER_COLLECTIONS.settings)
    .doc(SETTINGS_DOC)
    .get();
  const stored = recordOf(settings.get("notifications"));
  const flag = (key: NotificationId | "master") =>
    typeof stored[key] === "boolean" ?
      stored[key] as boolean :
      DEFAULT_ENABLED[key];
  return flag("master") && flag(id);
};

export const tokensOf = (user: DocumentData): string[] =>
  listOf(user.fcmToken).filter(
    (token): token is string => typeof token === "string" && token.length > 0,
  );

export const sendPush = async (
  uid: string,
  tokens: string[],
  title: string,
  body: string,
  data: Record<string, string>,
  isCapped = true,
): Promise<void> => {
  if (tokens.length === 0) return;
  const now = new Date();
  if (isCapped && !(await claimPushSlot(uid, now))) {
    await holdInApp(uid, title, body, now);
    return;
  }
  const response = await getMessaging().sendEachForMulticast({
    tokens,
    notification: {title, body},
    data,
    apns: {payload: {aps: {sound: "default"}}},
    android: {priority: "high", notification: {defaultSound: true}},
  });

  const stale = response.responses
    .map((result, index) => ({result, token: tokens[index]}))
    .filter(({result}) =>
      !result.success &&
      STALE_TOKEN_CODES.includes(result.error?.code ?? ""))
    .map(({token}) => token);
  if (stale.length === 0) return;

  await usersCollection.doc(uid).update({
    fcmToken: FieldValue.arrayRemove(...stale),
  }).catch((error) =>
    logger.error("sendPush: stale token cleanup failed", {uid, error}));
};
