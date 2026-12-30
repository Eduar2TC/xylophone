import 'package:flutter/services.dart';

/// Consulta el ajuste de vibración táctil del teléfono. Si está desactivado,
/// Android ignora las vibraciones de [HapticFeedback].
class SystemHaptics {
  static const channel = MethodChannel('xylophone/haptics');

  static Future<bool> isEnabled() async {
    try {
      return await channel.invokeMethod<bool>('isEnabled') ?? true;
    } on MissingPluginException {
      return true; // Plataforma sin este ajuste.
    } on PlatformException {
      return true;
    }
  }
}
