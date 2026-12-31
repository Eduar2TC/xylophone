import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/note_player.dart';
import 'package:xylophone/core/helpers/star_records.dart';
import 'package:xylophone/providers/notes_provider.dart';

/// Una nota que cae: hay que tocarla en el instante [due] de la partida.
class FallingNote {
  FallingNote({required this.sound, required this.due});

  final int sound;
  final Duration due;

  /// true si ya se acertó o se dejó pasar.
  bool isResolved = false;
}

/// Modo "Notas que caen": las notas de una melodía bajan por su barra y hay
/// que tocarlas cuando llegan al círculo.
class FallingNotesProvider extends ChangeNotifier {
  FallingNotesProvider(NotePlayer notePlayer, this._notes) {
    _subscription = notePlayer.played.listen(_onPlayed);
    _records.load().then((_) => notifyListeners());
  }

  /// Lo que tarda una nota en llegar al círculo.
  static const Duration travel = Duration(milliseconds: 1800);

  /// Margen para acertar, antes y después del momento exacto.
  static const Duration tolerance = Duration(milliseconds: 250);

  /// Las melodías van más despacio que al escucharlas.
  static const double _tempo = 0.6;

  final NotesProvider _notes;
  final StarRecords _records = StarRecords('best_stars_falling_');
  late final StreamSubscription<NotePlayed> _subscription;
  late final Ticker _ticker = Ticker(_onTick);
  final ValueNotifier<Duration> _elapsed = ValueNotifier(Duration.zero);

  Melody? _melody;
  List<FallingNote> _falling = const [];
  int _missed = 0;
  int _extraTaps = 0;
  bool _isCompleted = false;

  Melody? get melody => _melody;
  bool get isActive => _melody != null;
  bool get isCompleted => _isCompleted;

  /// Tiempo de partida. Cambia en cada fotograma, así que va aparte de
  /// [notifyListeners] para redibujar solo las notas que caen.
  ValueListenable<Duration> get elapsed => _elapsed;

  Iterable<FallingNote> notesFor(int sound) =>
      _falling.where((note) => note.sound == sound);

  /// Un toque a destiempo suele ser también una nota perdida: se cuenta una vez.
  int get mistakes => math.max(_missed, _extraTaps);

  /// Estrellas según los fallos: 3 hasta un 10 % de las notas, 2 hasta un 30 %,
  /// 1 hasta un 70 % y ninguna si se falla casi todo.
  int get stars {
    if (!_isCompleted) return 0;
    final ratio = mistakes / _falling.length;
    if (ratio <= 0.1) return maxStars;
    if (ratio <= 0.3) return 2;
    return ratio <= 0.7 ? 1 : 0;
  }

  int? bestStars(Melody melody) => _records[melody];

  void start(Melody melody) {
    _ticker.stop();
    _melody = melody;
    _missed = 0;
    _extraTaps = 0;
    _isCompleted = false;
    _elapsed.value = Duration.zero;

    _falling = [];
    var due = travel;
    for (final note in melody.notes) {
      _falling.add(FallingNote(sound: note.sound, due: due));
      due += melody.beat * (note.beats / _tempo);
    }
    notifyListeners();
    _notes.setShowAll(true);
    _ticker.start();
  }

  void stop() {
    if (_melody == null) return;
    _ticker.stop();
    _melody = null;
    _falling = const [];
    _isCompleted = false;
    notifyListeners();
    _notes.setShowAll(false);
  }

  void _onTick(Duration elapsed) {
    _elapsed.value = elapsed;
    for (final note in _falling) {
      if (!note.isResolved && elapsed > note.due + tolerance) {
        note.isResolved = true;
        _missed++;
      }
    }
    if (_falling.every((note) => note.isResolved)) _complete();
  }

  void _complete() {
    _ticker.stop();
    _isCompleted = true;
    _records.save(_melody!, stars);
    notifyListeners();
  }

  void _onPlayed(NotePlayed event) {
    if (_melody == null || _isCompleted) return;
    FallingNote? closest;
    var closestDistance = tolerance;
    for (final note in notesFor(event.sound)) {
      final distance = (note.due - _elapsed.value).abs();
      if (!note.isResolved && distance <= closestDistance) {
        closest = note;
        closestDistance = distance;
      }
    }
    if (closest != null) {
      closest.isResolved = true;
    } else if (!event.dragged) {
      // Las notas rozadas al deslizar no cuentan como fallo.
      _extraTaps++;
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    _ticker.dispose();
    _elapsed.dispose();
    super.dispose();
  }
}
