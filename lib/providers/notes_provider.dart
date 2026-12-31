import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';
import 'package:xylophone/core/models/note_data.dart';

class NotesProvider extends ChangeNotifier {
  static const _kNoteRange = 'note_range';

  static String _colorKey(int sound) => 'note_color_sound_$sound';

  NoteRange _range = NoteRange.eight;
  NoteRange? _minimumRange;

  /// Colores elegidos por el usuario, por sonido.
  final Map<int, Color> _colors = {};

  NotesProvider() {
    _loadFromPrefs();
  }

  /// Rango en pantalla: el elegido o, si hace falta, uno mayor temporal.
  NoteRange get range {
    final minimum = _minimumRange;
    return minimum != null && minimum.count > _range.count ? minimum : _range;
  }

  bool get canIncrease => _range != NoteRange.values.last;
  bool get canDecrease => _range != NoteRange.values.first;

  /// Notas en pantalla, de la más aguda a la más grave.
  List<NoteData> get notes => _withColors(range.notes);

  /// Las de todos los rangos, estén o no en pantalla.
  List<NoteData> get allNotes => _withColors(noteList);

  List<NoteData> _withColors(Iterable<NoteData> notes) => [
        for (final note in notes)
          note.withColor(_colors[note.sound] ?? note.color),
      ];

  Future<void> _loadFromPrefs() async {
    final prefs = await PrefsHelper.prefs;
    await _migrateColors(prefs);
    for (final note in noteList) {
      final color = prefs.getInt(_colorKey(note.sound));
      if (color != null) _colors[note.sound] = Color(color);
    }
    _range = switch (prefs.getString(_kNoteRange)) {
      // El rango grande tuvo antes 14 notas.
      'fourteen' => NoteRange.thirteen,
      final saved => NoteRange.values.asNameMap()[saved] ?? NoteRange.eight,
    };
    notifyListeners();
  }

  /// Antes los colores se guardaban por posición, de la nota 8 a la 1.
  Future<void> _migrateColors(SharedPreferences prefs) async {
    for (int i = 0; i < 8; i++) {
      final oldKey = 'note_color_$i';
      final color = prefs.getInt(oldKey);
      if (color == null) continue;
      await prefs.setInt(_colorKey(8 - i), color);
      await prefs.remove(oldKey);
    }
  }

  /// Cambia cuántas notas tiene el xilófono.
  Future<void> setRange(NoteRange range) async {
    _range = range;
    notifyListeners();
    await (await PrefsHelper.prefs).setString(_kNoteRange, range.name);
  }

  Future<void> increaseRange() async {
    if (canIncrease) await setRange(NoteRange.values[_range.index + 1]);
  }

  Future<void> decreaseRange() async {
    if (canDecrease) await setRange(NoteRange.values[_range.index - 1]);
  }

  /// Amplía el xilófono hasta [range] mientras una melodía lo necesite, sin
  /// cambiar el rango elegido. Con null vuelve al elegido.
  void setMinimumRange(NoteRange? range) {
    if (_minimumRange == range) return;
    _minimumRange = range;
    notifyListeners();
  }

  /// Restaura los colores originales.
  Future<void> resetColors() async {
    _colors.clear();
    notifyListeners();
    final prefs = await PrefsHelper.prefs;
    for (final note in noteList) {
      await prefs.remove(_colorKey(note.sound));
    }
  }

  Future<void> updateNoteColor(int sound, Color color) async {
    _colors[sound] = color;
    notifyListeners();
    await (await PrefsHelper.prefs).setInt(_colorKey(sound), color.toARGB32());
  }
}
