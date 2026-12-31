package dev.keyless.app.speech

import android.content.Context
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.os.Process
import android.os.SystemClock
import android.util.Log
import dev.keyless.app.data.Settings
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Turns microphone audio into text. All of it happens on one thread of its own, in the order it was asked for, so
 * audio can come in while the model is still loading. Incoming 50 ms mic chunks are coalesced into single batches so
 * Zapformer models never flood the worker queue on mobile CPUs.
 */
object Speech {
    private const val TAG = "Keyless"
    private const val RATE = 16_000
    private const val BEAM = 4

    /** Audio heard before the language is picked when multiple languages are chosen. */
    private const val DETECT_AFTER = 3 * RATE
    private const val DETECT_BY = 7 * RATE
    private const val SURE = .78f
    private const val KU_SORANI = "ku-Sorani"
    private const val KU_KURMANJI = "ku-Kurmanji"
    /** TinyLID confidence below which we stick to Sorani instead of flipping randomly to Kurmanji. */
    private const val KURMANJI_MIN_CONFIDENCE = .35f

    /** The model takes ~120 MB; it goes once nobody has dictated for this long. */
    private const val IDLE_MS = 5 * 60_000L

    class Result(val text: String, val lang: String, val seconds: Float)

    private val main = Handler(Looper.getMainLooper())
    private lateinit var work: Handler
    private var threads = 1

    // Only touched on the work thread.
    private var engine = 0L
    private var engineId: String? = null
    private var detector = 0L
    private var take: Take? = null

    fun init(c: Context) {
        val t = HandlerThread("keyless-speech", Process.THREAD_PRIORITY_DISPLAY).apply { start() }
        work = Handler(t.looper)
        work.post { threads = Native.pinThread().coerceIn(1, 4) }
    }

    /** One recording, from the first tap to its text. Call from the main thread. */
    class Take(val words: List<String>, val onPreview: (String) -> Unit) {
        internal val candidates = Packs.usable()
        internal val live = Settings.livePreview
        internal var lang: String? = candidates.singleOrNull()
        internal var handle = 0L
        internal var held = FloatArray(0) // audio waiting for its language
        internal var heldNext = DETECT_AFTER
        internal var samples = 0L
        internal var error: Throwable? = null
        internal var busyMs = 0L
        internal var shown = ""
        internal val queue = ConcurrentLinkedQueue<FloatArray>()
        internal val drainScheduled = AtomicBoolean(false)
        @Volatile internal var over = false
    }

    private val unload = Runnable {
        if (take == null) drop()
    }

    private fun drop() {
        if (engine != 0L) Native.free(engine)
        if (detector != 0L) Native.freeDetector(detector)
        engine = 0
        engineId = null
        detector = 0
    }

    /** Loads the likely model ahead of the first word. */
    fun warm() {
        work.post {
            try {
                if (take == null) engineFor(Packs.usable().first())
            } catch (e: Throwable) {
                Log.e(TAG, "cannot load the model", e)
            }
            rest()
        }
    }

    private fun rest() {
        work.removeCallbacks(unload)
        work.postDelayed(unload, IDLE_MS)
    }

    /** Lets go of a pack that is about to be deleted. */
    fun forget(pack: String) {
        work.post { if (take == null && engineId == pack) drop() }
    }

    private fun engineFor(lang: String): Long {
        val p = Packs.of(lang)
        if (engine != 0L && engineId == p.id) return engine
        val t = SystemClock.elapsedRealtime()
        if (engine != 0L) Native.free(engine)
        engine = 0
        engine = Native.load(Packs.model(p).path, Packs.asset("silero_vad.onnx").path, Packs.asset("tinypar.tpar").path, threads)
        engineId = p.id
        Log.i(TAG, "loaded ${p.id} in ${SystemClock.elapsedRealtime() - t} ms, $threads threads")
        return engine
    }

    fun begin(t: Take) {
        work.removeCallbacks(unload)
        work.post {
            take?.let { prev -> if (prev !== t) close(prev) }
            take = t
            attempt(t) {
                val l = t.lang
                if (l != null) open(t, l)
                else if (detector == 0L) detector = Native.loadDetector(Packs.asset("tinylid.bin").path, Packs.asset("silero_vad.onnx").path, threads)
            }
        }
    }

    private fun open(t: Take, lang: String) {
        t.lang = lang
        t.handle = Native.start(engineFor(lang), lang, t.words.toTypedArray(), BEAM, t.live)
        Log.i(TAG, "session started: lang=$lang live=${t.live} words=${t.words.size}")
    }

    private inline fun attempt(t: Take, f: () -> Unit) {
        if (t.error != null) return
        try {
            f()
        } catch (e: Throwable) {
            Log.e(TAG, "dictation failed", e)
            t.error = e
        }
    }

    /** More audio. Coalesces bursts into one JNI push so the worker thread never falls behind. */
    fun feed(t: Take, pcm: FloatArray) {
        if (t.over || pcm.isEmpty()) return
        t.queue.offer(pcm)
        if (t.drainScheduled.compareAndSet(false, true)) {
            work.post {
                t.drainScheduled.set(false)
                drain(t)
            }
        }
    }

    private fun drain(t: Take) {
        if (take !== t) return
        val chunks = ArrayList<FloatArray>()
        var total = 0
        while (true) {
            val c = t.queue.poll() ?: break
            chunks.add(c)
            total += c.size
        }
        if (total == 0) return
        val merged = if (chunks.size == 1) {
            chunks[0]
        } else {
            val out = FloatArray(total)
            var off = 0
            for (c in chunks) {
                System.arraycopy(c, 0, out, off, c.size)
                off += c.size
            }
            out
        }
        t.samples += merged.size
        attempt(t) {
            if (t.handle == 0L) {
                t.held += merged
                if (t.held.size >= t.heldNext) decide(t, false)
            } else {
                hear(t, merged)
            }
        }
    }

    private fun hear(t: Take, pcm: FloatArray) {
        val at = SystemClock.elapsedRealtime()
        val s = Native.push(t.handle, pcm, pcm.size)
        t.busyMs += SystemClock.elapsedRealtime() - at
        if (s != t.shown) {
            t.shown = s
            main.post { if (!t.over) t.onPreview(s) }
        }
    }

    /** Picks the language of the audio held so far and catches up on it. */
    private fun decide(t: Take, last: Boolean) {
        val p = FloatArray(1)
        var lang = Native.detect(detector, t.held, t.held.size, t.candidates.toTypedArray(), p)
        if (!last && (lang == null || (p[0] < SURE && t.held.size < DETECT_BY))) {
            t.heldNext = t.held.size + RATE
            return
        }
        if (lang == null) {
            if (last && t.candidates.contains(KU_SORANI)) {
                lang = KU_SORANI
            } else {
                return
            }
        }
        // TinyLID frequently scores real Sorani speech below 15% and flips it to Kurmanji; default to Sorani unless confident.
        if (lang == KU_KURMANJI && t.candidates.contains(KU_SORANI) && p[0] < KURMANJI_MIN_CONFIDENCE) {
            Log.i(TAG, "overriding low-confidence $lang (${p[0]}) -> $KU_SORANI")
            lang = KU_SORANI
        }
        Log.i(TAG, "detected $lang (${p[0]})")
        open(t, lang)
        val pcm = t.held
        t.held = FloatArray(0)
        hear(t, pcm)
    }

    /** Ends the take. `done` gets its text (empty: nothing was said), or null when the engine failed. */
    fun end(t: Take, done: (Result?) -> Unit) {
        t.over = true
        work.post {
            val at = SystemClock.elapsedRealtime()
            var text = ""
            drain(t)
            attempt(t) {
                if (t.handle == 0L && t.held.isNotEmpty()) decide(t, true)
                if (t.handle != 0L) {
                    val h = t.handle
                    t.handle = 0 // freed by finish, also when it throws
                    text = Native.finish(h)
                }
            }
            close(t)
            val s = t.samples.toFloat() / RATE
            Log.i(TAG, "%.1f s of audio: %d ms while listening, %d ms at the end, textLen=%d lang=%s".format(s, t.busyMs, SystemClock.elapsedRealtime() - at, text.length, t.lang))
            val r = if (t.error == null) Result(text, t.lang ?: t.candidates.first(), s) else null
            main.post { done(r) }
        }
    }

    fun cancel(t: Take) {
        t.over = true
        t.queue.clear()
        work.post { close(t) }
    }

    private fun close(t: Take) {
        t.queue.clear()
        if (t.handle != 0L) Native.cancel(t.handle)
        t.handle = 0
        t.held = FloatArray(0)
        if (take === t) take = null
        rest()
    }
}
