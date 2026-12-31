import {logger} from "firebase-functions";
import {onSchedule} from "firebase-functions/scheduler";
import {addDaysToKey, dayKeyAt, numberOf} from "../common/utils";
import {usersCollection} from "../constants/collections";
import {
  INSIGHT_MINUTE,
  ReminderContext,
  ReminderMessage,
  WATER_MINUTES,
  WORKOUT_MINUTES,
  buildInsightReminder,
  buildWaterReminder,
  buildWorkoutReminder,
} from "../helpers/daily.reminder.helper";
import {
  NotificationId,
  isNotificationEnabled,
  offsetsAtLocalTime,
  sendPush,
  tokensOf,
  usesPushSlot,
} from "../helpers/notification.helper";
import {statsDoc} from "../helpers/stats.helper";
import {isActiveUser, offsetOf} from "../helpers/user.clock.helper";

const WAVE_SENDER = "WAVE";
const WINDOW_MINUTES = 30;
const STREAK_ALERT_MINUTE = 20 * 60;
const WEEKLY_SUMMARY_MINUTE = 19 * 60;
const SUNDAY = 0;
const MAX_OFFSETS_PER_QUERY = 30;
const MS_PER_MINUTE = 60_000;

type StatsContext = Pick<ReminderContext, "uid" | "today" | "stats">;

export const streakAlertOf = (
  {stats, today}: StatsContext,
): ReminderMessage => {
  const streak = numberOf(stats.currentStreak);
  const activeToday = stats.today === today && numberOf(stats.todayScore) > 0;
  if (streak <= 0 || activeToday) return null;
  return {
    title: WAVE_SENDER,
    body: `Hey, your ${streak}-day streak is still waiting on you today. ` +
      "Log one meal, some water or a habit and you're good.",
  };
};

const WEEK_DAYS = 7;

export const weeklySummaryOf = (
  {stats, today}: StatsContext,
): ReminderMessage => {
  const average = numberOf(stats.weeklyAverage);
  const isRecent = typeof stats.today === "string" &&
    stats.today > addDaysToKey(today, -WEEK_DAYS);
  if (average <= 0 || !isRecent) return null;
  return {
    title: WAVE_SENDER,
    body: `That's a wrap on your week! You averaged ${average} on your ` +
      `FLOWW Score and you're on a ${numberOf(stats.currentStreak)}-day ` +
      "streak. Want to see how it went?",
  };
};

const sendReminders = async (
  id: NotificationId,
  localMinute: number,
  build: (
    context: ReminderContext,
  ) => ReminderMessage | Promise<ReminderMessage>,
  isLocalDay?: (weekday: number) => boolean,
): Promise<number> => {
  const now = new Date();
  const offsets = offsetsAtLocalTime(now, localMinute, WINDOW_MINUTES)
    .filter((offset) => !isLocalDay ||
      isLocalDay(new Date(now.getTime() + offset * MS_PER_MINUTE).getUTCDay()));
  let sent = 0;

  for (let index = 0; index < offsets.length;
    index += MAX_OFFSETS_PER_QUERY) {
    const batch = offsets.slice(index, index + MAX_OFFSETS_PER_QUERY);
    const users = await usersCollection
      .where("utcOffsetMinutes", "in", batch)
      .get();

    for (const doc of users.docs) {
      const user = doc.data();
      const tokens = tokensOf(user);
      if (!isActiveUser(user) || tokens.length === 0) continue;
      try {
        if (!(await isNotificationEnabled(doc.id, id))) continue;
        const offsetMinutes = offsetOf(user);
        const message = await build({
          uid: doc.id,
          today: dayKeyAt(now, offsetMinutes),
          stats: (await statsDoc(doc.id).get()).data() ?? {},
          offsetMinutes,
        });
        if (!message) continue;
        await sendPush(
          doc.id,
          tokens,
          message.title,
          message.body,
          {type: id},
          usesPushSlot(id),
        );
        sent++;
      } catch (error) {
        logger.error("sendReminders: user failed", {uid: doc.id, id, error});
      }
    }
  }
  return sent;
};

export const sendScheduledReminders = onSchedule(
  {schedule: "0,30 * * * *", timeZone: "UTC", timeoutSeconds: 540},
  async () => {
    const insights = await sendReminders(
      "wave_insights",
      INSIGHT_MINUTE,
      buildInsightReminder,
    );
    let workout = 0;
    for (const minute of WORKOUT_MINUTES) {
      workout += await sendReminders(
        "workout_reminder",
        minute,
        buildWorkoutReminder(minute),
      );
    }
    let water = 0;
    for (const minute of WATER_MINUTES) {
      water += await sendReminders(
        "water_reminder",
        minute,
        buildWaterReminder,
      );
    }
    const streak = await sendReminders(
      "streak_alerts",
      STREAK_ALERT_MINUTE,
      streakAlertOf,
    );
    const weekly = await sendReminders(
      "weekly_summary",
      WEEKLY_SUMMARY_MINUTE,
      weeklySummaryOf,
      (weekday) => weekday === SUNDAY,
    );
    logger.info("sendScheduledReminders: done", {
      insights,
      workout,
      water,
      streak,
      weekly,
    });
  },
);
