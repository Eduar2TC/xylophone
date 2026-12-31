import 'package:flutter/material.dart';
import 'package:xylophone/core/models/note_data.dart';

/// Todas las notas, de la más aguda a la más grave. Las de la segunda octava
/// repiten el color de la misma nota en la primera.
const List<NoteData> noteList = [
  NoteData(name: 'B', sound: 14, color: Color(0xFFdfcd6c)),
  NoteData(name: 'A', sound: 13, color: Color(0xFFe86b6a)),
  NoteData(name: 'G', sound: 12, color: Color(0xFF57bcac)),
  NoteData(name: 'F', sound: 11, color: Color(0xffa560c7)),
  NoteData(name: 'E', sound: 10, color: Color(0xffec9457)),
  NoteData(name: 'D', sound: 9, color: Color(0xff4cafe4)),
  NoteData(name: 'C', sound: 8, color: Color(0xff7473D4)),
  NoteData(name: 'B', sound: 7, color: Color(0xFFdfcd6c)),
  NoteData(name: 'A', sound: 6, color: Color(0xFFe86b6a)),
  NoteData(name: 'G', sound: 5, color: Color(0xFF57bcac)),
  NoteData(name: 'F', sound: 4, color: Color(0xffa560c7)),
  NoteData(name: 'E', sound: 3, color: Color(0xffec9457)),
  NoteData(name: 'D', sound: 2, color: Color(0xff4cafe4)),
  NoteData(name: 'C', sound: 1, color: Color(0xff8cbe5e)),
];

/// Cuántas notas tiene el xilófono, empezando por el Do grave.
enum NoteRange {
  five(5),
  eight(8),
  fourteen(14);

  const NoteRange(this.count);

  final int count;

  /// Notas del rango, de la más aguda a la más grave.
  Iterable<NoteData> get notes => noteList.skip(noteList.length - count);
}
