package com.repasscloud.healthjournal

/** Pure rules for writing user-chosen documents, kept testable on the JVM. */
internal object DocumentWrite {
    /**
     * Suggested file name with the local date, e.g.
     * health-journal-report-2026-12-10.pdf, so a new export does not offer
     * to replace an older one. The person can still rename it.
     */
    fun suggestedName(stem: String, extension: String, date: java.util.Date): String {
        val day = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.ROOT).format(date)
        return "$stem-$day.$extension"
    }

    /**
     * Truncate first. Plain "w" does not truncate on some document providers,
     * which would leave stale trailing bytes when replacing a larger file.
     * "w" remains as a fallback for providers that reject "wt"; read-back
     * verification still catches a stale tail.
     */
    val MODES = listOf("wt", "w")

    /** The written document must read back byte-for-byte. */
    fun matches(expected: ByteArray, actual: ByteArray?): Boolean =
        actual != null && expected.contentEquals(actual)
}
