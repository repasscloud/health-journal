package com.repasscloud.healthjournal

import android.content.Intent

/** What the reminder receiver does with the private alarm queue. */
internal enum class ReminderQueueAction {
    /** Re-register the cached plan of absolute UTC instants (same zone only). */
    REPLAY_CACHED,

    /** Cancel every alarm; slots were calculated in the old local zone. */
    INVALIDATE,

    /** Show one delivered reminder. */
    DELIVER,

    IGNORE,
}

/** Pure reminder decisions, kept free of Android services for JVM tests. */
internal object ReminderPolicy {
    const val DELIVER_ACTION = "com.repasscloud.healthjournal.REMINDER"
    const val MAX_PENDING = 64
    const val HORIZON_MILLIS = 7L * 24 * 60 * 60 * 1000

    fun forAction(action: String?): ReminderQueueAction = when (action) {
        // Stored slots are absolute instants, so a reboot, an app update or a
        // manual clock change leaves future ones valid. Past ones are dropped.
        Intent.ACTION_BOOT_COMPLETED,
        Intent.ACTION_MY_PACKAGE_REPLACED,
        Intent.ACTION_TIME_CHANGED -> ReminderQueueAction.REPLAY_CACHED
        // Local wall-clock slots move with the zone: recalculate in Dart.
        Intent.ACTION_TIMEZONE_CHANGED -> ReminderQueueAction.INVALIDATE
        DELIVER_ACTION -> ReminderQueueAction.DELIVER
        else -> ReminderQueueAction.IGNORE
    }

    /** Future, de-duplicated, ordered instants within the horizon and cap. */
    fun schedulable(times: List<Long>, now: Long): List<Long> =
        times.asSequence()
            .filter { it in (now + 1)..(now + HORIZON_MILLIS) }
            .distinct()
            .sorted()
            .take(MAX_PENDING)
            .toList()
}
