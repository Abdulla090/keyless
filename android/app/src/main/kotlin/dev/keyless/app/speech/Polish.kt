package dev.keyless.app.speech

/** Turns recognised text into text that fits where the cursor is. Plain functions, tested in PolishTest. */
object Polish {
    private val FILLER = Regex("""(?i)(?<![\p{L}\p{N}'’-])(?:u+m+|u+h+m*|e+rm+|h+m{2,}|m{3,})(?![\p{L}\p{N}'’-])""")

    /** Scripts written without spaces between words. */
    private val UNSPACED = setOf("zh", "ja", "yue", "th", "lo", "km", "my")

    /** Right-to-left languages supported by TinyASR. */
    private val RTL_CODES = setOf("ku-Sorani", "ar", "fa", "he", "ur", "ps", "ckb")

    private val SPACE_BEFORE_PUNCT = Regex("""\s+([,.!?;:،؟؛…])""")

    fun isRtl(lang: String): Boolean {
        val normalized = lang.trim()
        return normalized in RTL_CODES || normalized.substringBefore('-') in setOf("ar", "fa", "he", "ur", "ps", "ckb")
    }

    /** Canonical Kurdish Sorani Unicode fixes (ي/ى -> ی, ك -> ک, stray tatweel/BOM, script-aware punctuation). */
    fun normalizeSorani(input: String): String {
        val sb = StringBuilder(input.length)
        for (i in input.indices) {
            val c = input[i]
            when (c) {
                '\u064A', '\u0649' -> sb.append('\u06CC') // Arabic Yeh / Alef Maksura -> Kurdish ی
                '\u0643' -> sb.append('\u06A9')           // Arabic Kaf -> Kurdish ک
                '\u0640', '\uFEFF' -> Unit                // Remove tatweel & BOM
                ',' -> sb.append(if (hasArabicNeighbor(input, i)) '،' else ',')
                '?' -> sb.append(if (hasArabicNeighbor(input, i)) '؟' else '?')
                ';' -> sb.append(if (hasArabicNeighbor(input, i)) '؛' else ';')
                else -> sb.append(c)
            }
        }
        return sb.toString().replace(SPACE_BEFORE_PUNCT, "$1")
    }

    private fun isArabicScript(c: Char): Boolean {
        val code = c.code
        return code in 0x0600..0x06FF ||
            code in 0x0750..0x077F ||
            code in 0x08A0..0x08FF ||
            code in 0xFB50..0xFDFF ||
            code in 0xFE70..0xFEFF
    }

    private fun hasArabicNeighbor(s: String, idx: Int): Boolean {
        var l = idx - 1
        while (l >= 0 && s[l].isWhitespace()) l--
        var r = idx + 1
        while (r < s.length && s[r].isWhitespace()) r++
        val prev = if (l >= 0) s[l] else null
        val next = if (r < s.length) s[r] else null
        return (prev != null && isArabicScript(prev)) || (next != null && isArabicScript(next))
    }

    /** English words that never need a capital inside a sentence. */
    private val SMALL = setOf(
        "the", "a", "an", "and", "but", "or", "so", "because", "if", "when", "while", "that", "this", "these", "those", "it", "it's", "its",
        "he", "she", "we", "you", "they", "my", "your", "our", "their", "his", "her", "is", "are", "was", "were", "to", "in", "on", "at",
        "for", "from", "with", "of", "as", "by", "then", "also", "which", "who", "what", "where", "how", "why", "not", "just", "maybe",
        "there", "here", "about", "please", "can", "could", "will", "would", "should", "do", "does", "did", "have", "has", "let's", "let",
    )

    /** Fixes that don't depend on where the text goes. */
    fun clean(raw: String, lang: String, removeFillers: Boolean, normalizeKurdish: Boolean = true): String {
        var s = raw.trim()
        if (lang == "en") {
            s = s.replace('«', '"').replace('»', '"')
            if (removeFillers) s = withoutFillers(s)
        } else if (normalizeKurdish && (lang.equals("ku-Sorani", ignoreCase = true) || lang.equals("ckb", ignoreCase = true))) {
            s = normalizeSorani(s)
        } else if (normalizeKurdish && lang.equals("ku-Kurmanji", ignoreCase = true)) {
            s = s.replace('’', '\'').replace('‘', '\'').replace("\uFEFF", "").replace(SPACE_BEFORE_PUNCT, "$1")
        }
        // The model marks a sentence it thinks was cut off; the person just stopped there.
        return s.removeSuffix("...").removeSuffix("…").trimEnd()
    }

    private fun withoutFillers(s: String): String {
        val out = StringBuilder()
        var capital = false // the filler that opened this sentence took its capital along
        fun add(from: Int, to: Int) {
            var part = s.substring(from, to)
            if (capital) {
                part = part.trimStart(' ')
                if (part.isEmpty()) return
                part = part.replaceFirstChar { it.uppercaseChar() }
                capital = false
            } else if (out.isEmpty() || out.last().isWhitespace()) {
                part = part.trimStart(' ')
            }
            out.append(part)
        }
        var at = 0
        for (m in FILLER.findAll(s)) {
            add(at, m.range.first)
            at = m.range.last + 1
            // Its own punctuation goes with it, unless that ends a sentence with other words in it.
            val mark = s.substring(at).takeWhile { it in ",.…-?!" }
            at += mark.length
            if (capital || out.isBlank() || out.trimEnd().last() in ".?!\n") {
                capital = true
            } else {
                val end = mark.firstOrNull { it in ".?!" } ?: continue
                while (out.isNotEmpty() && out.last() in " ,") out.setLength(out.length - 1)
                out.append(end)
            }
        }
        add(at, s.length)
        return out.toString().trim()
    }

    /**
     * What to type so `text` reads on from `before` and into `after`, the characters around the cursor (null: unknown,
     * so nothing is assumed).
     */
    fun fit(text: String, lang: String, before: CharSequence?, after: CharSequence?, multiline: Boolean): String {
        var s = if (multiline) text else text.replace(Regex("""\s*\n+\s*"""), " ")
        if (s.isEmpty()) return s
        val spaced = lang.substringBefore('-') !in UNSPACED
        if (!before.isNullOrEmpty()) {
            val last = before.last()
            if (lang == "en" && midSentence(before)) s = lowerFirst(s)
            if (spaced && !last.isWhitespace() && last !in "([{\"'“‘«/-@#_" && s.first() !in ",.;:?!،؛؟)]}”’»%\n") s = " $s"
        }
        if (spaced && !after.isNullOrEmpty() && after.first().isLetterOrDigit()) {
            // The sentence goes on after the cursor.
            s = "$s "
        }
        return s
    }

    private fun midSentence(before: CharSequence): Boolean {
        val t = before.trimEnd(' ')
        return t.isNotEmpty() && (t.last().isLetterOrDigit() || t.last() in ",;(")
    }

    private fun lowerFirst(s: String): String {
        val word = s.takeWhile { it.isLetter() || it == '\'' || it == '’' }
        return if (word.lowercase().replace('’', '\'') in SMALL) s.replaceFirstChar { it.lowercaseChar() } else s
    }
}
