import 'package:flutter/material.dart';

/// Dibujos de notas musicales. Las partes de cada uno se pintan por separado,
/// para que no se vacíen donde se cruzan.
abstract final class MusicNoteShapes {
  /// Lado de la zona de cada dibujo, con sitio alrededor para una sombra.
  static const double cell = 64;

  static final List<List<Path>> all = [
    _singleNote(flags: 1),
    _beamedNotes(beams: 1),
    _singleNote(flags: 2),
    _beamedNotes(beams: 2),
  ];

  /// Corchea, o semicorchea con dos [flags].
  static List<Path> _singleNote({required int flags}) => [
        _noteHead(const Offset(27, 46)),
        Path()..addRect(const Rect.fromLTRB(31, 14, 34, 45)),
        for (int i = 0; i < flags; i++)
          (Path()
                ..moveTo(31, 14)
                ..cubicTo(33, 23, 46, 24, 41, 38)
                ..cubicTo(42, 30, 36, 27, 31, 26)
                ..close())
              .shift(Offset(0, 8.0 * i)),
      ];

  /// Dos corcheas unidas, o dos semicorcheas con dos [beams].
  static List<Path> _beamedNotes({required int beams}) => [
        _noteHead(const Offset(20, 48)),
        _noteHead(const Offset(41, 45)),
        Path()..addRect(const Rect.fromLTRB(24, 18, 27, 47)),
        Path()..addRect(const Rect.fromLTRB(45, 15, 48, 44)),
        for (int i = 0; i < beams; i++)
          Path()
            ..addPolygon([
              Offset(24, 17 + 8.5 * i),
              Offset(48, 14 + 8.5 * i),
              Offset(48, 20 + 8.5 * i),
              Offset(24, 23 + 8.5 * i),
            ], true),
      ];

  static Path _noteHead(Offset center) => (Path()
        ..addOval(
            Rect.fromCenter(center: Offset.zero, width: 15, height: 11)))
      .transform((Matrix4.translationValues(center.dx, center.dy, 0)
            ..rotateZ(-0.35))
          .storage);
}
