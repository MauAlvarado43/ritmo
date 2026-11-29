package dev.localfirst.fitness_local_first

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test
import java.time.ZonedDateTime
import java.time.Instant

class ReminderScheduleTest {
    @Test fun upcomingTimeUsesLocalDate() {
        val now = ZonedDateTime.parse("2026-10-12T13:59:00-06:00[America/Mexico_City]")
        assertEquals(ZonedDateTime.parse("2026-10-12T14:00:00-06:00[America/Mexico_City]").toInstant().toEpochMilli(), ReminderScheduler.nextTime(840, now))
    }
    @Test fun deliveredTimeMovesToTomorrowAtTheSameLocalHour() {
        val now = ZonedDateTime.parse("2026-12-31T14:00:00-06:00[America/Mexico_City]")
        assertEquals(ZonedDateTime.parse("2027-01-01T14:00:00-06:00[America/Mexico_City]").toInstant().toEpochMilli(), ReminderScheduler.nextTime(840, now))
    }
    @Test fun daylightSavingDoesNotShiftTheChosenHour() {
        val now = ZonedDateTime.parse("2026-03-07T08:00:00-05:00[America/New_York]")
        val next = Instant.ofEpochMilli(ReminderScheduler.nextTime(480, now)).atZone(now.zone)
        assertEquals(8, next.hour)
        assertEquals(8, next.dayOfMonth)
        assertEquals(23L * 3600000, next.toInstant().toEpochMilli() - now.toInstant().toEpochMilli())
    }
    @Test fun invalidMinutesAreRejected() {
        assertThrows(IllegalArgumentException::class.java) { ReminderScheduler.nextTime(-1) }
        assertThrows(IllegalArgumentException::class.java) { ReminderScheduler.nextTime(1440) }
    }
    @Test fun reopeningKeepsAnUndeliveredOccurrence() {
        val now = ZonedDateTime.parse("2026-10-12T14:20:00-06:00[America/Mexico_City]")
        val due = now.minusMinutes(20).toInstant().toEpochMilli()
        assertEquals(due, ReminderScheduler.restoredTime(840, due, now))
        assertEquals(ReminderScheduler.nextTime(840, now), ReminderScheduler.restoredTime(840, due - 86400000, now))
    }
    @Test fun timezoneChangesRecalculateTheLocalHour() {
        val now = ZonedDateTime.parse("2026-10-12T12:00:00-06:00[America/Mexico_City]")
        val oldZone = ZonedDateTime.parse("2026-10-12T14:00:00-05:00[America/New_York]").toInstant().toEpochMilli()
        assertEquals(ReminderScheduler.nextTime(840, now), ReminderScheduler.restoredTime(840, oldZone, now))
    }
}
