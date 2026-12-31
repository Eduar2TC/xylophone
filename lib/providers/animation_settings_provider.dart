import 'package:flutter/material.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';

class AnimationSettingsProvider extends ChangeNotifier {
  /// Conserva el nombre de cuando era una letra, para no perder lo guardado.
  static const _kMusicNotesEnabled = 'label_animation_enabled';
  static const _kParticlesEnabled = 'particles_enabled';
  static const _kVibrationAnimationEnabled = 'vibration_animation_enabled';

  bool _musicNotesEnabled = true;
  bool _particlesEnabled = true;
  bool _vibrationAnimationEnabled = true;

  AnimationSettingsProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await PrefsHelper.prefs;
    _musicNotesEnabled = prefs.getBool(_kMusicNotesEnabled) ?? true;
    _particlesEnabled = prefs.getBool(_kParticlesEnabled) ?? true;
    _vibrationAnimationEnabled = prefs.getBool(_kVibrationAnimationEnabled) ?? true;
    notifyListeners();
  }

  // --- getters ---
  bool get musicNotesEnabled => _musicNotesEnabled;
  bool get particlesEnabled => _particlesEnabled;
  bool get vibrationAnimationEnabled => _vibrationAnimationEnabled;
  // --- setters (persisten en SharedPreferences) ---
  Future<void> setMusicNotesEnabled(bool v) async {
    _musicNotesEnabled = v;
    notifyListeners();
    await (await PrefsHelper.prefs).setBool(_kMusicNotesEnabled, v);
  }

  Future<void> setParticlesEnabled(bool v) async {
    _particlesEnabled = v;
    notifyListeners();
    await (await PrefsHelper.prefs).setBool(_kParticlesEnabled, v);
  }

  Future<void> setVibrationAnimationEnabled(bool v) async {
    _vibrationAnimationEnabled = v;
    notifyListeners();
    await (await PrefsHelper.prefs).setBool(_kVibrationAnimationEnabled, v);
  }
}
