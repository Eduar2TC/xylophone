import 'dart:async';
import 'dart:ui';

import 'package:xylophone/core/helpers/haptics.dart';
import 'package:xylophone/core/helpers/sound.dart';
import 'package:xylophone/providers/feedback_settings_provider.dart';

/// Aviso de que ha sonado una nota. [position] es el punto global del toque, o
/// null si no la tocó un dedo.
typedef NotePlayed = ({int sound, Offset? position});

/// Único punto desde el que se toca una nota, venga de un dedo o del código.
class NotePlayer {
  NotePlayer(this._settings);

  final FeedbackSettingsProvider _settings;
  final _played = StreamController<NotePlayed>.broadcast(sync: true);

  /// Las notas en pantalla lo escuchan para mostrar sus animaciones.
  Stream<NotePlayed> get played => _played.stream;

  void play(
    int sound, {
    Offset? position,
    NoteVibration vibration = NoteVibration.soft,
  }) {
    if (_settings.soundEnabled) Sound.playSound(sound);
    if (_settings.hapticEnabled) Haptics.vibrate(vibration);
    _played.add((sound: sound, position: position));
  }

  void dispose() => _played.close();
}
