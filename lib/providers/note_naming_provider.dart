import 'package:flutter/material.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';

/// Sistema usado para mostrar el nombre de las notas.
enum NoteNaming {
  english('C, D, E'),
  latin('Do, Re, Mi');

  const NoteNaming(this.example);

  final String example;

  static const _latinNames = {
    'C': 'Do',
    'D': 'Re',
    'E': 'Mi',
    'F': 'Fa',
    'G': 'Sol',
    'A': 'La',
    'B': 'Si',
  };

  /// Convierte el nombre interno de una nota (inglés) al que se muestra.
  String labelFor(String noteName) => switch (this) {
        NoteNaming.english => noteName,
        NoteNaming.latin => _latinNames[noteName] ?? noteName,
      };
}

class NoteNamingProvider extends ChangeNotifier {
  static const _kNoteNaming = 'note_naming';

  NoteNaming _naming = NoteNaming.english;

  NoteNamingProvider() {
    _loadFromPrefs();
  }

  NoteNaming get naming => _naming;

  Future<void> _loadFromPrefs() async {
    final saved = (await PrefsHelper.prefs).getString(_kNoteNaming);
    _naming = NoteNaming.values.asNameMap()[saved] ?? NoteNaming.english;
    notifyListeners();
  }

  Future<void> setNaming(NoteNaming naming) async {
    _naming = naming;
    notifyListeners();
    await (await PrefsHelper.prefs).setString(_kNoteNaming, naming.name);
  }
}
