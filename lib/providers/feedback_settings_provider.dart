import 'package:flutter/material.dart';
import 'package:xylophone/core/helpers/haptics.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';

/// Ajuste de la vibración del teléfono al tocar una nota.
class FeedbackSettingsProvider extends ChangeNotifier {
  static const _kHapticEnabled = 'haptic_enabled';

  bool _hapticEnabled = false;
  bool _hapticAvailable = true;

  FeedbackSettingsProvider() {
    _loadFromPrefs();
  }

  bool get hapticEnabled => _hapticEnabled;

  /// false si el dispositivo no puede vibrar.
  bool get hapticAvailable => _hapticAvailable;

  Future<void> _loadFromPrefs() async {
    final prefs = await PrefsHelper.prefs;
    _hapticEnabled = prefs.getBool(_kHapticEnabled) ?? false;
    _hapticAvailable = await Haptics.isAvailable();
    notifyListeners();
  }

  Future<void> setHapticEnabled(bool value) async {
    _hapticEnabled = value;
    notifyListeners();
    await (await PrefsHelper.prefs).setBool(_kHapticEnabled, value);
  }
}
