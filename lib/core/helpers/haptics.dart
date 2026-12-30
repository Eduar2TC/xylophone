import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Vibración del dispositivo al tocar una nota.
class Haptics {
  @visibleForTesting
  static const channel = MethodChannel('xylophone/haptics');

  static Future<void> vibrate() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        // HapticFeedback no vibra si la vibración táctil del sistema está
        // desactivada; el canal nativo usa la categoría de juegos.
        await channel.invokeMethod<void>('vibrate');
      } else {
        await HapticFeedback.mediumImpact();
      }
    } catch (e) {
      debugPrint('Error al vibrar: $e');
    }
  }
}
