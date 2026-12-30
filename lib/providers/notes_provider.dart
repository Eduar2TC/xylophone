import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/notes_constants.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';
import 'package:xylophone/core/models/note_data.dart';

class NotesProvider extends ChangeNotifier {
  List<NoteData> notes = List<NoteData>.from(noteList);

  NotesProvider() {
    loadColors();
  }

  Future<void> loadColors() async {
    for (int i = 0; i < notes.length; i++) {
      final colorValue = (await PrefsHelper.prefs).getInt('note_color_$i');
      if (colorValue != null) {
        notes[i] = NoteData(
          name: notes[i].name,
          sound: notes[i].sound,
          color: Color(colorValue),
        );
      }
    }
    notifyListeners();
  }

  Future<void> removeNote(int index) async {
    if (index < 0 || index >= notes.length) return;
    notes.removeAt(index);
    notifyListeners();
  }

  Future<void> addNote() async {
    if (notes.length < noteList.length) {
      final nextNote = noteList[notes.length];
      final noteIndex = notes.length;
      
      Color noteColor = nextNote.color;
      final colorValue = (await PrefsHelper.prefs).getInt('note_color_$noteIndex');
      if (colorValue != null) {
        noteColor = Color(colorValue);
      }
      
      notes.add(NoteData(
        name: nextNote.name,
        sound: nextNote.sound,
        color: noteColor,
      ));
      notifyListeners();
    }
  }

  /// Añade o quita notas del final hasta que haya [count].
  Future<void> setNoteCount(int count) async {
    while (notes.length < count && notes.length < noteList.length) {
      await addNote();
    }
    while (notes.length > count) {
      await removeNote(notes.length - 1);
    }
  }

  /// Restaura los colores originales sin cambiar qué notas están visibles.
  Future<void> resetColors() async {
    final defaults = {for (final note in noteList) note.sound: note};
    notes = [for (final note in notes) defaults[note.sound]!];
    notifyListeners();

    final prefs = await PrefsHelper.prefs;
    for (int i = 0; i < noteList.length; i++) {
      await prefs.remove('note_color_$i');
    }
  }

  Future<void> updateNoteColor(int index, Color color) async {
    if (index < 0 || index >= notes.length) return;
    if (index >= 0 && index < notes.length) {
      notes[index] = NoteData(name: notes[index].name, sound: notes[index].sound, color: color);
    }
    (await PrefsHelper.prefs).setInt('note_color_$index', color.toARGB32());
    notifyListeners();
  }
}
