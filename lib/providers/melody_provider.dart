import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/haptics.dart';
import 'package:xylophone/core/helpers/note_player.dart';

/// Toca melodías nota a nota a través de [NotePlayer].
class MelodyProvider extends ChangeNotifier {
  MelodyProvider(this._notePlayer);

  final NotePlayer _notePlayer;
  Timer? _timer;
  Melody? _current;

  /// Melodía que está sonando, o null.
  Melody? get current => _current;
  bool get isPlaying => _current != null;

  /// Empieza [melody] desde el principio y corta la que estuviera sonando.
  void play(Melody melody) {
    _timer?.cancel();
    _current = melody;
    notifyListeners();
    _playFrom(melody, 0);
  }

  void stop() {
    _timer?.cancel();
    if (_current == null) return;
    _current = null;
    notifyListeners();
  }

  void _playFrom(Melody melody, int index) {
    if (index >= melody.notes.length) return stop();
    final note = melody.notes[index];
    // Sin vibración: nadie está tocando la pantalla.
    _notePlayer.play(note.sound, vibration: NoteVibration.none);
    _timer = Timer(melody.beat * note.beats, () => _playFrom(melody, index + 1));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
