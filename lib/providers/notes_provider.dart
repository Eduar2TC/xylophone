import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';
import 'package:xylophone/core/models/note_data.dart';

class NotesProvider extends ChangeNotifier {
  static const _kNoteRange = 'note_range';

  static String _colorKey(int sound) => 'note_color_sound_$sound';

  NoteRange _range = NoteRange.eight;
  int _visibleCount = NoteRange.eight.count;
  bool _showAll = false;

  /// Colores elegidos por el usuario, por sonido.
  final Map<int, Color> _colors = {};

  NotesProvider() {
    _loadFromPrefs();
  }

  NoteRange get range => _range;

  /// Notas visibles, de la más aguda a la más grave.
  List<NoteData> get notes => [
        for (final note
            in _range.notes.take(_showAll ? _range.count : _visibleCount))
          note.withColor(_colors[note.sound] ?? note.color),
      ];

  Future<void> _loadFromPrefs() async {
    final prefs = await PrefsHelper.prefs;
    await _migrateColors(prefs);
    for (final note in noteList) {
      final color = prefs.getInt(_colorKey(note.sound));
      if (color != null) _colors[note.sound] = Color(color);
    }
    _range = NoteRange.values.asNameMap()[prefs.getString(_kNoteRange)] ??
        NoteRange.eight;
    _visibleCount = _range.count;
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

  /// Cambia cuántas notas tiene el xilófono y las muestra todas.
  Future<void> setRange(NoteRange range) async {
    _range = range;
    _visibleCount = range.count;
    notifyListeners();
    await (await PrefsHelper.prefs).setString(_kNoteRange, range.name);
  }

  /// Quita la nota más grave de las visibles.
  void removeNote() {
    if (_visibleCount == 0) return;
    _visibleCount--;
    notifyListeners();
  }

  void addNote() {
    if (_visibleCount == _range.count) return;
    _visibleCount++;
    notifyListeners();
  }

  /// Muestra todas las notas sin olvidar cuáles había quitado el usuario.
  void setShowAll(bool showAll) {
    if (_showAll == showAll) return;
    _showAll = showAll;
    notifyListeners();
  }

  /// Restaura los colores originales sin cambiar qué notas están visibles.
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
