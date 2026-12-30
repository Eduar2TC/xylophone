import 'package:flutter/material.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';

/// Ajustes de la respuesta al tocar una nota: sonido y vibración del teléfono.
class FeedbackSettingsProvider extends ChangeNotifier {
  static const _kSoundEnabled = 'sound_enabled';
  static const _kHapticEnabled = 'haptic_enabled';

  bool _soundEnabled = true;
  bool _hapticEnabled = true;

  FeedbackSettingsProvider() {
    _loadFromPrefs();
  }

  bool get soundEnabled => _soundEnabled;
  bool get hapticEnabled => _hapticEnabled;

  Future<void> _loadFromPrefs() async {
    final prefs = await PrefsHelper.prefs;
    _soundEnabled = prefs.getBool(_kSoundEnabled) ?? true;
    _hapticEnabled = prefs.getBool(_kHapticEnabled) ?? true;
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    notifyListeners();
    await (await PrefsHelper.prefs).setBool(_kSoundEnabled, value);
  }

  Future<void> setHapticEnabled(bool value) async {
    _hapticEnabled = value;
    notifyListeners();
    await (await PrefsHelper.prefs).setBool(_kHapticEnabled, value);
  }
}
