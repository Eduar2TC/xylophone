/// Una nota de una melodía: qué suena y cuántos pulsos dura.
typedef MelodyNote = ({int sound, double beats});

/// Melodías que la app toca sola. Los sonidos van de 1 (Do) a 8 (Do agudo).
enum Melody {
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
