package com.repasscloud.healthjournal

import android.content.Intent
import org.junit.Assert.assertEquals
import org.junit.Test

class ReminderPolicyTest {
    @Test
    fun manualClockChangeReplaysTheCachedPlanInsteadOfCancellingIt() {
        assertEquals(
            ReminderQueueAction.REPLAY_CACHED,
            ReminderPolicy.forAction(Intent.ACTION_TIME_CHANGED),
        )
    }

    @Test
    fun rebootAndAppUpdateReplayTheCachedPlan() {
        assertEquals(
            ReminderQueueAction.REPLAY_CACHED,
            ReminderPolicy.forAction(Intent.ACTION_BOOT_COMPLETED),
        )
        assertEquals(
            ReminderQueueAction.REPLAY_CACHED,
            ReminderPolicy.forAction(Intent.ACTION_MY_PACKAGE_REPLACED),
        )
    }

    @Test
    fun timeZoneChangeInvalidatesLocalSlots() {
        assertEquals(
            ReminderQueueAction.INVALIDATE,
            ReminderPolicy.forAction(Intent.ACTION_TIMEZONE_CHANGED),
        )
    }

    @Test
    fun onlyTheAppsOwnDeliveryActionShowsAReminder() {
        assertEquals(
            ReminderQueueAction.DELIVER,
            ReminderPolicy.forAction("com.repasscloud.healthjournal.REMINDER"),
        )
        assertEquals(ReminderQueueAction.IGNORE, ReminderPolicy.forAction("other.ACTION"))
        assertEquals(ReminderQueueAction.IGNORE, ReminderPolicy.forAction(null))
    }

    @Test
    fun replayDropsPastAndFarFutureTimesThenOrdersAndDeduplicates() {
        val now = 1_000_000L
        val hour = 60L * 60 * 1000
        val times = listOf(
            now - hour, // passed while the clock moved: dropped
            now, // not strictly in the future: dropped
            now + 2 * hour,
            now + hour,
            now + hour, // duplicate
            now + ReminderPolicy.HORIZON_MILLIS, // horizon edge: kept
            now + ReminderPolicy.HORIZON_MILLIS + 1, // beyond horizon: dropped
        )
        assertEquals(
            listOf(now + hour, now + 2 * hour, now + ReminderPolicy.HORIZON_MILLIS),
            ReminderPolicy.schedulable(times, now),
        )
    }

    @Test
    fun replayIsCappedAtThePendingLimit() {
        val now = 0L
        val times = (1..200).map { it * 1000L }
        val result = ReminderPolicy.schedulable(times, now)
        assertEquals(ReminderPolicy.MAX_PENDING, result.size)
        assertEquals(times.take(ReminderPolicy.MAX_PENDING), result)
    }
}
