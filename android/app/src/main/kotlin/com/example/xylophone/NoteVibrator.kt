package com.example.xylophone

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

    @Suppress("DEPRECATION")
    fun vibrate() {
        when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU ->
                vibrator.vibrate(
                    VibrationEffect.createOneShot(PULSE_MS, AMPLITUDE),
                    VibrationAttributes.createForUsage(VibrationAttributes.USAGE_MEDIA),
                )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O ->
                // Antes de Android 13, un efecto de menos de 5 s se trata como
                // vibración táctil aunque se indique otro uso. El silencio final
                // lo evita; la siguiente nota reemplaza lo que quede.
                vibrator.vibrate(
                    VibrationEffect.createWaveform(
                        longArrayOf(PULSE_MS, SILENCE_MS),
                        intArrayOf(AMPLITUDE, 0),
                        -1,
                    ),
                    gameAudio,
                )
            else -> vibrator.vibrate(PULSE_MS, gameAudio)
        }
    }

    private companion object {
        const val PULSE_MS = 30L
        const val SILENCE_MS = 5000L
        const val AMPLITUDE = 180
    }
}
