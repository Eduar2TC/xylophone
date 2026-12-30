import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Intensidad de la vibración al sonar una nota.
enum NoteVibration {
  none,

  /// Al tocar una nota.
  soft,

  /// Al deslizar por las notas: casi imperceptible, para que no moleste.
  faint,
}

/// Vibración del dispositivo al tocar una nota.
class Haptics {
  @visibleForTesting
  static const channel = MethodChannel('xylophone/haptics');

  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  /// Indica si el dispositivo tiene motor de vibración.
  static Future<bool> isAvailable() async {
    if (!_isAndroid) return true;
    try {
      return await channel.invokeMethod<bool>('isAvailable') ?? false;
    } catch (e) {
      debugPrint('Error al consultar la vibración: $e');
      return false;
    }
  }

  static Future<void> vibrate(NoteVibration vibration) async {
    if (vibration == NoteVibration.none) return;
    try {
      if (_isAndroid) {
        // HapticFeedback no vibra si la vibración táctil del sistema está
        // desactivada; el canal nativo usa la categoría de juegos.
        await channel.invokeMethod<void>('vibrate', vibration.name);
      } else if (vibration == NoteVibration.faint) {
        await HapticFeedback.selectionClick();
      } else {
        await HapticFeedback.lightImpact();
      }
    } catch (e) {
      debugPrint('Error al vibrar: $e');
    }
  }
}
