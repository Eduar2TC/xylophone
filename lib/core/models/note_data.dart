import 'package:flutter/material.dart';

@immutable
class NoteData {
  final String name;

  /// Identifica la nota y su archivo de audio: 1 es el Do grave.
  final int sound;
  final Color color;

  const NoteData({required this.name, required this.sound, required this.color});

  NoteData withColor(Color color) =>
      NoteData(name: name, sound: sound, color: color);
}
