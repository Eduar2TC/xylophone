package app.quantizedlabs.xylotapp

import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager

/**
 * Vibra al tocar una nota como parte del instrumento (uso de juego/multimedia).
 * Así depende del ajuste de la app y no de la vibración táctil del sistema.
 */
class NoteVibrator(context: Context) {
    private val vibrator: Vibrator =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(VibratorManager::class.java).defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
        }

    private val gameAudio =
        AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).build()

    /** Falso en dispositivos sin motor, como muchas tablets. */
    val isAvailable: Boolean
        get() = vibrator.hasVibrator()

    /** Toque suave, o casi imperceptible si [faint] (al deslizar el dedo). */
    @Suppress("DEPRECATION")
    fun vibrate(faint: Boolean) {
        // Sin control de intensidad, el pulso leve sería tan fuerte como el normal.
        if (faint && !canControlAmplitude()) return

        val duration = if (faint) FAINT_MS else SOFT_MS
        val amplitude = if (faint) FAINT_AMPLITUDE else SOFT_AMPLITUDE
        when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU ->
                vibrator.vibrate(
                    VibrationEffect.createOneShot(duration, amplitude),
                    VibrationAttributes.createForUsage(VibrationAttributes.USAGE_MEDIA),
                )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O ->
                // Antes de Android 13, un efecto de menos de 5 s se trata como
                // vibración táctil aunque se indique otro uso. El silencio final
                // lo evita; la siguiente nota reemplaza lo que quede.
                vibrator.vibrate(
                    VibrationEffect.createWaveform(
                        longArrayOf(duration, SILENCE_MS),
                        intArrayOf(amplitude, 0),
                        -1,
                    ),
                    gameAudio,
                )
            else -> vibrator.vibrate(duration, gameAudio)
        }
    }

    private fun canControlAmplitude(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && vibrator.hasAmplitudeControl()

    private companion object {
        // Intensidad de 1 a 255.
        const val SOFT_MS = 10L
        const val SOFT_AMPLITUDE = 35
        const val FAINT_MS = 6L
        const val FAINT_AMPLITUDE = 18
        const val SILENCE_MS = 5000L
    }
}
