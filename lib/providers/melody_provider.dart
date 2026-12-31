import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/providers/notes_provider.dart';

/// Toca melodías nota a nota a través de [NotePlayer].
class MelodyProvider extends ChangeNotifier {
  MelodyProvider(this._notePlayer, this._notes);

  final NotePlayer _notePlayer;
  final NotesProvider _notes;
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
    _notes.setMinimumRange(melody.minimumRange);
    _playFrom(melody, 0);
  }

  void stop() {
    _timer?.cancel();
    if (_current == null) return;
    _current = null;
    notifyListeners();
    _notes.setMinimumRange(null);
  }

  void _playFrom(Melody melody, int index) {
    if (index >= melody.notes.length) return stop();
    final note = melody.notes[index];
    // Sin vibración: nadie está tocando la pantalla.
    _notePlayer.play(note.sound, vibrate: false);
    _timer = Timer(melody.beat * note.beats, () => _playFrom(melody, index + 1));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
