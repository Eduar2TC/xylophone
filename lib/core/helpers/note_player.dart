import 'dart:async';
import 'dart:ui';

import 'package:xylophone/core/helpers/haptics.dart';
import 'package:xylophone/core/helpers/sound.dart';
import 'package:xylophone/providers/feedback_settings_provider.dart';

/// Aviso de que ha sonado una nota. [position] es el punto global del toque, o
/// null si no la tocó un dedo. [dragged] indica que se llegó a ella deslizando.
typedef NotePlayed = ({int sound, Offset? position, bool dragged});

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
    bool dragged = false,
    bool vibrate = true,
  }) {
    Sound.playSound(sound);
    if (vibrate && _settings.hapticEnabled) {
      Haptics.vibrate(dragged ? NoteVibration.faint : NoteVibration.soft);
    }
    _played.add((sound: sound, position: position, dragged: dragged));
  }

  void dispose() => _played.close();
}
