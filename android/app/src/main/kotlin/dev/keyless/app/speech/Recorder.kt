package dev.keyless.app.speech

import android.annotation.SuppressLint
import android.content.Context
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioRecord
import android.media.AudioRecordingConfiguration
import android.media.MediaRecorder.AudioSource
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.util.Log
import kotlin.concurrent.thread
import kotlin.math.log10
import kotlin.math.sqrt

/** The microphone: 16 kHz mono in pieces of 1/20 s, with how loud each is. */
class Recorder(
    private val context: Context,
    private val onAudio: (FloatArray) -> Unit, // on the recorder's thread
    private val onLevel: (Float) -> Unit, // 0..1, on the main thread
    private val onSilenced: (Boolean) -> Unit, // another app holds the microphone; main thread
    private val onError: () -> Unit, // main thread
) {
    private val main = Handler(Looper.getMainLooper())
    @Volatile private var on = false
    @Volatile private var activeRecord: AudioRecord? = null
    private var loop: Thread? = null
    private var clip: ShortArray? = null
    private var heard = 0
    private var loud = -38.0

    @SuppressLint("MissingPermission")
    private fun openRecord(source: Int, bufferBytes: Int): AudioRecord? {
        val r = try {
            AudioRecord(source, RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, bufferBytes)
        } catch (e: Exception) {
            Log.w("Keyless", "mic source $source failed to construct", e)
            return null
        }
        if (r.state != AudioRecord.STATE_INITIALIZED) {
            Log.w("Keyless", "mic source $source not initialized")
            runCatching { r.release() }
            return null
        }
        return try {
            r.startRecording()
            check(r.recordingState == AudioRecord.RECORDSTATE_RECORDING)
            r
        } catch (e: Exception) {
            Log.w("Keyless", "mic source $source failed to start", e)
            runCatching { r.release() }
            null
        }
    }

    /** Needs RECORD_AUDIO. False when the microphone can't be opened. */
    fun start(): Boolean {
        val min = AudioRecord.getMinBufferSize(RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
        if (min <= 0) return false
        val bufferBytes = maxOf(min * 2, RATE * 2)
        // Prefer VOICE_RECOGNITION; fall back to MIC on devices/ROMs where consecutive VOICE_RECOGNITION opens fail.
        val r = openRecord(AudioSource.VOICE_RECOGNITION, bufferBytes)
            ?: openRecord(AudioSource.MIC, bufferBytes)
            ?: return false

        activeRecord = r
        val watch = object : AudioManager.AudioRecordingCallback() {
            override fun onRecordingConfigChanged(configs: MutableList<AudioRecordingConfiguration>) {
                configs.firstOrNull { it.clientAudioSessionId == r.audioSessionId }?.let { onSilenced(it.isClientSilenced) }
            }
        }
        runCatching { r.registerAudioRecordingCallback(main::post, watch) }
        on = true
        heard = 0
        loud = -38.0
        var totalSamples = 0L
        var peakSample = 0f

        loop = thread(name = "keyless-mic") {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_AUDIO)
            val buf = ShortArray(PIECE)
            clip = TestMic.clip(context)
            var failed = false
            try {
                while (on) {
                    val n = r.read(buf, 0, PIECE)
                    if (n < 0) {
                        failed = on
                        break
                    }
                    if (n > 0) {
                        totalSamples += n
                        val p = piece(buf, n)
                        if (p > peakSample) peakSample = p
                    }
                }
                // Drain whatever was already captured before stop completed.
                while (!failed) {
                    val n = r.read(buf, 0, PIECE, AudioRecord.READ_NON_BLOCKING)
                    if (n <= 0) break
                    totalSamples += n
                    val p = piece(buf, n)
                    if (p > peakSample) peakSample = p
                }
            } catch (e: Exception) {
                if (on) {
                    Log.e("Keyless", "mic read error", e)
                    failed = true
                }
            } finally {
                runCatching { r.unregisterAudioRecordingCallback(watch) }
                runCatching {
                    if (r.recordingState == AudioRecord.RECORDSTATE_RECORDING) r.stop()
                }
                runCatching { r.release() }
                if (activeRecord === r) activeRecord = null
                Log.i("Keyless", "mic released: samples=$totalSamples peak=$peakSample failed=$failed")
                if (failed) main.post(onError)
            }
        }
        return true
    }

    private fun piece(buf: ShortArray, n: Int): Float {
        if (n == 0) return 0f
        clip?.let { c ->
            for (i in 0 until n) buf[i] = c.getOrElse(heard + i) { 0 }
            heard += n
        }
        val f = FloatArray(n)
        var sum = 0.0
        var peak = 0f
        for (i in 0 until n) {
            val v = buf[i] / 32768f
            f[i] = v
            val av = if (v < 0f) -v else v
            if (av > peak) peak = av
            sum += v * v
        }
        onAudio(f)
        // Phones record at very different volumes, so the bars are drawn against the loudest of the last seconds.
        val db = 20 * log10(sqrt(sum / n) + 1e-7)
        loud = maxOf(loud - .15, db, -38.0)
        val level = ((db - loud + RANGE_DB) / RANGE_DB).coerceIn(0.0, 1.0).toFloat()
        main.post { if (on) onLevel(level) }
        return peak
    }

    /** Stops immediately, unblocking read(), and waits until AudioRecord is fully released. */
    fun stop() {
        on = false
        runCatching {
            val r = activeRecord
            if (r != null && r.recordingState == AudioRecord.RECORDSTATE_RECORDING) {
                r.stop()
            }
        }
        loop?.join(2000)
        loop = null
    }

    companion object {
        const val RATE = 16_000
        private const val PIECE = RATE / 20
        private const val RANGE_DB = 32
    }
}
