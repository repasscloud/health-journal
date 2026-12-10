package com.repasscloud.healthjournal

/** Pure rules for writing user-chosen documents, kept testable on the JVM. */
internal object DocumentWrite {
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
