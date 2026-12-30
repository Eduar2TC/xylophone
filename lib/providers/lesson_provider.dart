import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/providers/notes_provider.dart';

/// Modo "Seguir la luz": ilumina la siguiente nota de una melodía y espera a
/// que se toque para avanzar.
class LessonProvider extends ChangeNotifier {
  LessonProvider(NotePlayer notePlayer, this._notes) {
    _subscription = notePlayer.played.listen(_onPlayed);
  }

  final NotesProvider _notes;
  late final StreamSubscription<NotePlayed> _subscription;

  Melody? _melody;
  int _step = 0;
  int? _previousNoteCount;

  /// Melodía que se está practicando, o null.
  Melody? get melody => _melody;
  bool get isActive => _melody != null;

  /// Posición en la melodía de la nota iluminada.
  int get step => _step;

  /// true cuando ya se han tocado todas las notas.
  bool get isCompleted => _melody != null && _step >= _melody!.notes.length;

  /// Sonido de la nota iluminada, o null si no hay ninguna.
  int? get targetSound =>
      _melody == null || isCompleted ? null : _melody!.notes[_step].sound;

  Future<void> start(Melody melody) async {
    _melody = melody;
    _step = 0;
    // Hacen falta todas las notas; al terminar se vuelve a las que había.
    _previousNoteCount ??= _notes.notes.length;
    notifyListeners();
    await _notes.setNoteCount(noteList.length);
  }

  Future<void> stop() async {
    if (_melody == null) return;
    final noteCount = _previousNoteCount!;
    _melody = null;
    _step = 0;
    _previousNoteCount = null;
    notifyListeners();
    await _notes.setNoteCount(noteCount);
  }

  void _onPlayed(NotePlayed event) {
    if (event.sound != targetSound) return;
    _step++;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
