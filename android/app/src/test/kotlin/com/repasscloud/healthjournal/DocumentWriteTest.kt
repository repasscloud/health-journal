package com.repasscloud.healthjournal

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DocumentWriteTest {
    @Test
    fun suggestedNamesCarryTheLocalDate() {
        val calendar = java.util.Calendar.getInstance()
        calendar.set(2026, java.util.Calendar.DECEMBER, 10, 9, 30)
        assertEquals(
            "health-journal-report-2026-12-10.pdf",
            DocumentWrite.suggestedName("health-journal-report", "pdf", calendar.time)
        )
    }

    @Test
    fun truncatingModeIsTriedFirst() {
        assertEquals(listOf("wt", "w"), DocumentWrite.MODES)
    }

    @Test
    fun aStaleTrailingTailFailsVerification() {
        val backup = byteArrayOf(1, 2, 3)
        // An overwritten larger file that the provider did not truncate.
        assertFalse(DocumentWrite.matches(backup, byteArrayOf(1, 2, 3, 9, 9)))
        assertFalse(DocumentWrite.matches(backup, byteArrayOf(1, 2)))
        assertFalse(DocumentWrite.matches(backup, null))
        assertTrue(DocumentWrite.matches(backup, byteArrayOf(1, 2, 3)))
    }
}
