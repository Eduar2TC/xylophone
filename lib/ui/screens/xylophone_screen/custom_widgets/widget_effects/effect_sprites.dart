import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:xylophone/core/helpers/music_note_shapes.dart';

/// Una zona del atlas. [anchor] es la punta de la chispa dentro de ella.
typedef SparkSprite = ({Rect rect, Offset anchor});

/// Imágenes de las chispas y las notas musicales, con su desenfoque ya aplicado.
class EffectSprites {
  EffectSprites({required this.devicePixelRatio})
      // Con la raíz, y no con el valor completo, las chispas tienen un tamaño
      // cómodo tanto en pantallas normales como en las de mucha densidad.
      : sparkScale = math.sqrt(devicePixelRatio) {
    _buildSparks();
    _buildMusicNotes();
  }

  /// Formas de chispa distintas entre las que se elige al azar.
  static const int sparkCount = 16;

  /// Tamaño máximo de una nota musical durante su animación. Se dibujan a ese
  /// tamaño para que nunca haya que ampliarlas.
  static const double maxMusicNoteScale = 1.5;

  static const double musicNoteCell = MusicNoteShapes.cell;

  final double devicePixelRatio;
  final double sparkScale;

  /// En blanco: el color se aplica al dibujar cada una.
  late final ui.Image sparkAtlas;
  final List<SparkSprite> trails = [];
  final List<SparkSprite> heads = [];

  /// En blanco con sombra negra: al colorearlas, la sombra sigue negra.
  late final ui.Image musicNoteAtlas;
  final List<Rect> musicNotes = [];

  void _buildSparks() {
    final random = math.Random(7);
    const glowMargin = 10.0;
    // La estela más larga y la más ancha, con sitio para el desenfoque.
    final cell = Size(
      16 * sparkScale + 2 * (glowMargin + 2.5 * sparkScale * 1.75),
      2 * (glowMargin + 2.5 * sparkScale * 1.75),
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(devicePixelRatio);

    for (int i = 0; i < sparkCount; i++) {
      // Repartidas de cortas a largas, para que haya de todos los tamaños.
      final length = (6 + 10 * i / (sparkCount - 1)) * sparkScale;
      final width = (1 + random.nextDouble() * 1.5) * sparkScale;

      for (final (column, sprites) in [trails, heads].indexed) {
        final origin = Offset(cell.width * column, cell.height * i);
        final tip = origin + Offset(cell.width - cell.height / 2, cell.height / 2);
        if (column == 0) {
          final line = Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(
            tip - Offset(length, 0),
            tip,
            line
              ..color = Colors.white.withValues(alpha: 0.25)
              ..strokeWidth = width * 3.5
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
          );
          canvas.drawLine(
            tip - Offset(length, 0),
            tip,
            line
              ..color = Colors.white
              ..strokeWidth = width
              ..maskFilter = null,
          );
        } else {
          canvas.drawCircle(tip, width * 1.2, Paint()..color = Colors.white);
        }
        sprites.add((
          rect: (origin * devicePixelRatio) & (cell * devicePixelRatio),
          anchor: (tip - origin) * devicePixelRatio,
        ));
      }
    }
    sparkAtlas = _toImage(
      recorder,
      Size(cell.width * 2, cell.height * sparkCount) * devicePixelRatio,
    );
  }

  void _buildMusicNotes() {
    final resolution = devicePixelRatio * maxMusicNoteScale;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(resolution);
    final shadow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final fill = Paint()..color = Colors.white;
    for (final (i, parts) in MusicNoteShapes.all.indexed) {
      final origin = Offset(musicNoteCell * i, 0);
      for (final paint in [shadow, fill]) {
        for (final part in parts) {
          canvas.drawPath(part.shift(origin), paint);
        }
      }
      musicNotes.add(
        (origin * resolution) & (const Size.square(musicNoteCell) * resolution),
      );
    }
    musicNoteAtlas = _toImage(
      recorder,
      Size(musicNoteCell * MusicNoteShapes.all.length, musicNoteCell) * resolution,
    );
  }

  ui.Image _toImage(ui.PictureRecorder recorder, Size size) {
    final picture = recorder.endRecording();
    final image = picture.toImageSync(size.width.ceil(), size.height.ceil());
    picture.dispose();
    return image;
  }

  void dispose() {
    sparkAtlas.dispose();
    musicNoteAtlas.dispose();
  }
}
