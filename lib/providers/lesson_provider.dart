import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';
import 'package:xylophone/providers/notes_provider.dart';

/// Modo "Seguir la luz": ilumina la siguiente nota de una melodía y espera a
/// que se toque para avanzar.
class LessonProvider extends ChangeNotifier {
  LessonProvider(NotePlayer notePlayer, this._notes) {
    _subscription = notePlayer.played.listen(_onPlayed);
    _loadBestStars();
  }

  static const int maxStars = 3;

  static String _bestStarsKey(Melody melody) => 'best_stars_${melody.name}';

  final NotesProvider _notes;
  late final StreamSubscription<NotePlayed> _subscription;

  Melody? _melody;
  int _step = 0;
  int _mistakes = 0;
  final Map<Melody, int> _bestStars = {};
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

  /// Notas equivocadas en la práctica actual.
  int get mistakes => _mistakes;

  /// Estrellas según los fallos: 3 hasta un 5 % de las notas, 2 hasta un 20 %
  /// y 1 por completar la melodía.
  int get stars {
    if (!isCompleted) return 0;
    final ratio = _mistakes / _melody!.notes.length;
    if (ratio <= 0.05) return maxStars;
    return ratio <= 0.2 ? 2 : 1;
  }

  /// Mejor resultado guardado de [melody], o null si nunca se completó.
  int? bestStars(Melody melody) => _bestStars[melody];

  Future<void> _loadBestStars() async {
    final prefs = await PrefsHelper.prefs;
    for (final melody in Melody.values) {
      final saved = prefs.getInt(_bestStarsKey(melody));
      if (saved != null) _bestStars[melody] = saved;
    }
    notifyListeners();
  }

  Future<void> _saveBestStars(Melody melody, int stars) async {
    if (stars <= (_bestStars[melody] ?? 0)) return;
    _bestStars[melody] = stars;
    await (await PrefsHelper.prefs).setInt(_bestStarsKey(melody), stars);
  }

  Future<void> start(Melody melody) async {
    _melody = melody;
    _step = 0;
    _mistakes = 0;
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
    if (targetSound == null) return;
    if (event.sound != targetSound) {
      // Las notas rozadas al deslizar no cuentan como fallo.
      if (!event.dragged) _mistakes++;
      return;
    }
    _step++;
    if (isCompleted) _saveBestStars(_melody!, stars);
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
