package com.flowwfitness.app

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.net.Uri
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.request.AggregateRequest
import androidx.health.connect.client.time.TimeRangeFilter
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.util.Locale
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.pow
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeoutOrNull
import org.json.JSONArray
import org.json.JSONObject

class TrackedRemindersChannel(private val context: Context) {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != REPLACE_ALL_METHOD) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                val style = JSONObject()
                for (key in listOf("channelId", "channelName", "channelDescription", "sound")) {
                    style.putOpt(key, call.argument<String>(key))
                }
                TrackedReminders.replaceAll(
                    context,
                    JSONArray(call.argument<String>("reminders") ?: "[]"),
                    style,
                )
                result.success(null)
            } catch (e: Exception) {
                result.error("schedule_failed", e.message, null)
            }
        }
    }

    companion object {
        private const val CHANNEL = "floww/tracked_reminders"
        private const val REPLACE_ALL_METHOD = "replaceAll"
    }
}

class TrackedReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != TrackedReminders.FIRE_ACTION) {
            TrackedReminders.scheduleNext(context)
            return
        }
        val pending = goAsync()
        CoroutineScope(Dispatchers.IO).launch {
            try {
                TrackedReminders.fireDue(context)
            } catch (e: Exception) {
                Log.e(TrackedReminders.TAG, "reminder failed", e)
            } finally {
                pending.finish()
            }
        }
    }
}

class TrackedReminderText(private val tracked: JSONObject) {
    private val goal = tracked.optDouble("goal", 0.0)
    private val decimals = tracked.optInt("decimals")

    fun value(reading: Double?): Double = max(
        (reading ?: 0.0) / max(tracked.optDouble("readingsPerUnit", 1.0), 1.0),
        tracked.optDouble("logged", 0.0),
    )

    fun isDone(value: Double): Boolean = goal > 0 && value >= goal

    fun copy(value: Double): Pair<String, String> {
        val key = if (value <= 0) "idle" else if (isDone(value)) "done" else "progress"
        val template = tracked.optJSONObject(key) ?: JSONObject()
        val scale = 10.0.pow(decimals)
        val shown = floor(value * scale) / scale
        val left = max(goal - shown, 0.0)
        fun fill(text: String) = text
            .replace("{value}", format(shown))
            .replace("{left}", format(left))
        return fill(template.optString("title")) to fill(template.optString("body"))
    }

    private fun format(value: Double): String {
        val text = String.format(Locale.US, "%,.${decimals}f", value)
        return if (decimals > 0) text.trimEnd('0').trimEnd('.') else text
    }
}

object TrackedReminders {
    const val TAG = "TrackedReminders"
    const val FIRE_ACTION = "com.flowwfitness.app.TRACKED_REMINDER"

    private const val PREFS = "floww_tracked_reminders"
    private const val REMINDERS_KEY = "reminders"
    private const val STYLE_KEY = "style"
    private const val FLUTTER_PREFS = "FlutterSharedPreferences"
    private const val CONNECTED_KEY = "flutter.health_connected"
    private const val REPEAT_DAYS = 14L
    private val DEVICE_SOURCES = setOf("steps", "sleep")
    private const val SLEEP_LEAD_HOURS = 12L
    private const val READ_TIMEOUT_MS = 6000L
    private const val REQUEST_CODE = 22000
    private const val BASE_NOTIFICATION_ID = 22000
    private const val NOTIFICATION_ID_RANGE = 1000

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    @Synchronized
    fun replaceAll(context: Context, reminders: JSONArray, style: JSONObject) {
        prefs(context).edit()
            .putString(REMINDERS_KEY, reminders.toString())
            .putString(STYLE_KEY, style.toString())
            .commit()
        scheduleNext(context)
    }

    private fun load(context: Context): List<JSONObject> {
        val stored = JSONArray(prefs(context).getString(REMINDERS_KEY, "[]"))
        return List(stored.length()) { stored.getJSONObject(it) }
    }

    @Synchronized
    fun scheduleNext(context: Context) {
        val alarms = context.getSystemService(AlarmManager::class.java) ?: return
        val intent = PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            Intent(context, TrackedReminderReceiver::class.java).setAction(FIRE_ACTION),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val next = load(context).minOfOrNull { it.getLong("at") }
        if (next == null) {
            alarms.cancel(intent)
        } else {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, next, intent)
        }
    }

    suspend fun fireDue(context: Context) {
        val zone = ZoneId.systemDefault()
        val now = Instant.now()
        val today = now.atZone(zone).toLocalDate()
        val due = takeDue(context, now, zone)
        val readings = mutableMapOf<String, Double?>()
        for (reminder in due) {
            val day = Instant.ofEpochMilli(reminder.getLong("at")).atZone(zone).toLocalDate()
            if (day != today) continue
            val tracked = reminder.getJSONObject("tracked")
            val source = tracked.optString("source")
            if (source !in readings) readings[source] = read(context, source, today, now, zone)
            val text = TrackedReminderText(tracked)
            val value = text.value(readings[source])
            val isDaily = tracked.optBoolean("isDaily")
            if (!isDaily && text.isDone(value)) continue
            val (title, body) = if (readings[source] == null && reminder.has("title")) {
                reminder.optString("title") to reminder.optString("body")
            } else {
                text.copy(value)
            }
            show(context, notificationId(tracked.optString("habitId"), isDaily), title, body)
        }
    }

    @Synchronized
    private fun takeDue(context: Context, now: Instant, zone: ZoneId): List<JSONObject> {
        val (due, later) = load(context).partition { it.getLong("at") <= now.toEpochMilli() }
        val kept = later.toMutableList()
        val slots = later.map(::slotOf).toMutableSet()
        for (reminder in due) {
            val next = repeated(reminder, now, zone) ?: continue
            if (slots.add(slotOf(next))) kept.add(next)
        }
        prefs(context).edit().putString(REMINDERS_KEY, JSONArray(kept).toString()).commit()
        scheduleNext(context)
        return due
    }

    fun repeated(reminder: JSONObject, now: Instant, zone: ZoneId): JSONObject? {
        val tracked = reminder.getJSONObject("tracked")
        if (!tracked.optBoolean("isDaily")) return null
        var next = Instant.ofEpochMilli(reminder.getLong("at")).atZone(zone)
        while (!next.toInstant().isAfter(now)) next = next.plusDays(REPEAT_DAYS)
        val until = tracked.optString("until")
        if (until.isNotEmpty() && next.toLocalDate().isAfter(LocalDate.parse(until))) return null
        return JSONObject()
            .put("at", next.toInstant().toEpochMilli())
            .put("tracked", JSONObject(tracked.toString()).put("logged", 0))
    }

    private fun slotOf(reminder: JSONObject): String {
        val tracked = reminder.getJSONObject("tracked")
        return "${tracked.optString("habitId")}|${tracked.optBoolean("isDaily")}|" +
            reminder.getLong("at")
    }

    private fun notificationId(habitId: String, isDaily: Boolean): Int =
        BASE_NOTIFICATION_ID + "$habitId|$isDaily".hashCode().mod(NOTIFICATION_ID_RANGE)

    private suspend fun read(
        context: Context,
        source: String,
        today: LocalDate,
        now: Instant,
        zone: ZoneId,
    ): Double? {
        val isConnected = context
            .getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
            .getBoolean(CONNECTED_KEY, false)
        if (!isConnected || source !in DEVICE_SOURCES) return null
        val dayStart = today.atStartOfDay(zone)
        return try {
            withTimeoutOrNull(READ_TIMEOUT_MS) {
                val client = HealthConnectClient.getOrCreate(context)
                if (source == "sleep") {
                    val range = TimeRangeFilter.between(
                        dayStart.minusHours(SLEEP_LEAD_HOURS).toInstant(),
                        now,
                    )
                    val metric = SleepSessionRecord.SLEEP_DURATION_TOTAL
                    client.aggregate(AggregateRequest(setOf(metric), range))[metric]
                        ?.toMinutes()?.toDouble()
                } else {
                    val range = TimeRangeFilter.between(dayStart.toInstant(), now)
                    val metric = StepsRecord.COUNT_TOTAL
                    client.aggregate(AggregateRequest(setOf(metric), range))[metric]?.toDouble()
                }
            }
        } catch (e: Exception) {
            Log.w(TAG, "health read unavailable", e)
            null
        }
    }

    private fun show(context: Context, id: Int, title: String, body: String) {
        val manager = NotificationManagerCompat.from(context)
        if (!manager.areNotificationsEnabled()) return
        val style = JSONObject(prefs(context).getString(STYLE_KEY, "{}") ?: "{}")
        val channelId = style.optString("channelId", "habit_reminder")
        createChannel(context, channelId, style)
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val notification = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(
                launch?.let {
                    PendingIntent.getActivity(
                        context,
                        id,
                        it,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    )
                },
            )
            .build()
        try {
            manager.notify(id, notification)
        } catch (e: SecurityException) {
            Log.w(TAG, "notifications not allowed", e)
        }
    }

    private fun createChannel(context: Context, id: String, style: JSONObject) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (manager.getNotificationChannel(id) != null) return
        val channel = NotificationChannel(
            id,
            style.optString("channelName", "Habit reminders"),
            NotificationManager.IMPORTANCE_HIGH,
        )
        channel.description = style.optString("channelDescription")
        val sound = style.optString("sound")
        if (sound.isNotEmpty()) {
            channel.setSound(
                Uri.parse("${ContentResolver.SCHEME_ANDROID_RESOURCE}://${context.packageName}/raw/$sound"),
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
        }
        manager.createNotificationChannel(channel)
    }
}
