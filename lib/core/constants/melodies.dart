import 'package:xylophone/core/constants/notes_constants.dart';

/// Una nota de una melodía: qué suena y cuántos pulsos dura.
typedef MelodyNote = ({int sound, double beats});

/// Melodías de la app, de más fácil a más difícil. Usan solo los sonidos de 1
/// (Do) a 8 (Do agudo).
enum Melody {
  mary(beat: Duration(milliseconds: 450), notes: [
    (sound: 3, beats: 1), (sound: 2, beats: 1), (sound: 1, beats: 1),
    (sound: 2, beats: 1), //
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 3, beats: 2), //
    (sound: 2, beats: 1), (sound: 2, beats: 1), (sound: 2, beats: 2), //
    (sound: 3, beats: 1), (sound: 5, beats: 1), (sound: 5, beats: 2), //
    (sound: 3, beats: 1), (sound: 2, beats: 1), (sound: 1, beats: 1),
    (sound: 2, beats: 1), //
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 3, beats: 1),
    (sound: 3, beats: 1), //
    (sound: 2, beats: 1), (sound: 2, beats: 1), (sound: 3, beats: 1),
    (sound: 2, beats: 1), //
    (sound: 1, beats: 4), //
  ]),

  twinkle(beat: Duration(milliseconds: 450), notes: [
    ..._twinkleTheme,
    (sound: 5, beats: 1), (sound: 5, beats: 1), //
    (sound: 4, beats: 1), (sound: 4, beats: 1),
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 2, beats: 2),
    (sound: 5, beats: 1), (sound: 5, beats: 1),
    (sound: 4, beats: 1), (sound: 4, beats: 1),
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 2, beats: 2),
    ..._twinkleTheme,
  ]),

  /// El final está adaptado: el original baja a un Sol que este xilófono no tiene.
  frereJacques(beat: Duration(milliseconds: 450), notes: [
    (sound: 1, beats: 1), (sound: 2, beats: 1), (sound: 3, beats: 1),
    (sound: 1, beats: 1), //
    (sound: 1, beats: 1), (sound: 2, beats: 1), (sound: 3, beats: 1),
    (sound: 1, beats: 1), //
    (sound: 3, beats: 1), (sound: 4, beats: 1), (sound: 5, beats: 2), //
    (sound: 3, beats: 1), (sound: 4, beats: 1), (sound: 5, beats: 2), //
    (sound: 5, beats: 0.5), (sound: 6, beats: 0.5), (sound: 5, beats: 0.5),
    (sound: 4, beats: 0.5), (sound: 3, beats: 1), (sound: 1, beats: 1), //
    (sound: 5, beats: 0.5), (sound: 6, beats: 0.5), (sound: 5, beats: 0.5),
    (sound: 4, beats: 0.5), (sound: 3, beats: 1), (sound: 1, beats: 1), //
    (sound: 1, beats: 1), (sound: 5, beats: 1), (sound: 1, beats: 2), //
    (sound: 1, beats: 1), (sound: 5, beats: 1), (sound: 1, beats: 2), //
  ]),

  odeToJoy(beat: Duration(milliseconds: 450), notes: [
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 4, beats: 1),
    (sound: 5, beats: 1), //
    (sound: 5, beats: 1), (sound: 4, beats: 1), (sound: 3, beats: 1),
    (sound: 2, beats: 1), //
    (sound: 1, beats: 1), (sound: 1, beats: 1), (sound: 2, beats: 1),
    (sound: 3, beats: 1), //
    (sound: 3, beats: 1.5), (sound: 2, beats: 0.5), (sound: 2, beats: 2), //
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 4, beats: 1),
    (sound: 5, beats: 1), //
    (sound: 5, beats: 1), (sound: 4, beats: 1), (sound: 3, beats: 1),
    (sound: 2, beats: 1), //
    (sound: 1, beats: 1), (sound: 1, beats: 1), (sound: 2, beats: 1),
    (sound: 3, beats: 1), //
    (sound: 2, beats: 1.5), (sound: 1, beats: 0.5), (sound: 1, beats: 2), //
  ]),

  /// Solo el estribillo.
  jingleBells(beat: Duration(milliseconds: 380), notes: [
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 3, beats: 2), //
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 3, beats: 2), //
    (sound: 3, beats: 1), (sound: 5, beats: 1), (sound: 1, beats: 1.5),
    (sound: 2, beats: 0.5), //
    (sound: 3, beats: 4), //
    (sound: 4, beats: 1), (sound: 4, beats: 1), (sound: 4, beats: 1.5),
    (sound: 4, beats: 0.5), //
    (sound: 4, beats: 1), (sound: 3, beats: 1), (sound: 3, beats: 1),
    (sound: 3, beats: 0.5), (sound: 3, beats: 0.5), //
    (sound: 3, beats: 1), (sound: 2, beats: 1), (sound: 2, beats: 1),
    (sound: 3, beats: 1), //
    (sound: 2, beats: 2), (sound: 5, beats: 2), //
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 3, beats: 2), //
    (sound: 3, beats: 1), (sound: 3, beats: 1), (sound: 3, beats: 2), //
    (sound: 3, beats: 1), (sound: 5, beats: 1), (sound: 1, beats: 1.5),
    (sound: 2, beats: 0.5), //
    (sound: 3, beats: 4), //
    (sound: 4, beats: 1), (sound: 4, beats: 1), (sound: 4, beats: 1.5),
    (sound: 4, beats: 0.5), //
    (sound: 4, beats: 1), (sound: 3, beats: 1), (sound: 3, beats: 1),
    (sound: 3, beats: 0.5), (sound: 3, beats: 0.5), //
    (sound: 5, beats: 1), (sound: 5, beats: 1), (sound: 4, beats: 1),
    (sound: 2, beats: 1), //
    (sound: 1, beats: 4), //
  ]),

  /// El final está adaptado: el original usa Si bemol y Re agudo, que este
  /// xilófono no tiene.
  cucaracha(beat: Duration(milliseconds: 400), notes: [
    (sound: 1, beats: 0.5), (sound: 1, beats: 0.5), (sound: 1, beats: 0.5),
    (sound: 4, beats: 1.5), (sound: 6, beats: 1),
    (sound: 1, beats: 0.5), (sound: 1, beats: 0.5), (sound: 1, beats: 0.5),
    (sound: 4, beats: 1.5), (sound: 6, beats: 2.5),
    (sound: 4, beats: 1.5), (sound: 4, beats: 0.5),
    (sound: 3, beats: 0.5), (sound: 3, beats: 0.5),
    (sound: 2, beats: 0.5), (sound: 2, beats: 0.5), (sound: 1, beats: 2.5),
    (sound: 1, beats: 0.5), (sound: 1, beats: 0.5), (sound: 1, beats: 0.5),
    (sound: 3, beats: 1.5), (sound: 5, beats: 1),
    (sound: 1, beats: 0.5), (sound: 1, beats: 0.5), (sound: 1, beats: 0.5),
    (sound: 3, beats: 1.5), (sound: 5, beats: 2.5),
    (sound: 8, beats: 1.5), (sound: 8, beats: 0.5),
    (sound: 8, beats: 0.5), (sound: 6, beats: 0.5),
    (sound: 6, beats: 0.5), (sound: 5, beats: 0.5), (sound: 4, beats: 2),
  ]);

  const Melody({required this.beat, required this.notes});

  /// El rango más pequeño en el que se puede tocar entera.
  NoteRange get minimumRange => NoteRange.values
      .firstWhere((range) => notes.every((note) => note.sound <= range.count));

  /// Duración de un pulso.
  final Duration beat;
  final List<MelodyNote> notes;
}

const List<MelodyNote> _twinkleTheme = [
  (sound: 1, beats: 1), (sound: 1, beats: 1), //
  (sound: 5, beats: 1), (sound: 5, beats: 1),
  (sound: 6, beats: 1), (sound: 6, beats: 1), (sound: 5, beats: 2),
  (sound: 4, beats: 1), (sound: 4, beats: 1),
  (sound: 3, beats: 1), (sound: 3, beats: 1),
  (sound: 2, beats: 1), (sound: 2, beats: 1), (sound: 1, beats: 2),
];
