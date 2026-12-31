import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Una zona del atlas. [anchor] es la punta de la chispa dentro de ella.
typedef SparkSprite = ({Rect rect, Offset anchor});

/// Una letra ya dibujada. [size] incluye el margen de la sombra y [textSize]
/// es solo el texto.
typedef LabelSprite = ({ui.Image image, Size size, Size textSize});

/// Imágenes de las chispas y las letras, con su desenfoque ya aplicado.
class EffectSprites {
  EffectSprites({required this.devicePixelRatio, required this.textScaler})
      // Con la raíz, y no con el valor completo, las chispas tienen un tamaño
      // cómodo tanto en pantallas normales como en las de mucha densidad.
      : sparkScale = math.sqrt(devicePixelRatio) {
    _buildSparks();
  }

  /// Formas de chispa distintas entre las que se elige al azar.
  static const int sparkCount = 16;

  /// Tamaño máximo de una letra durante su animación. Se dibujan a ese tamaño
  /// para que nunca haya que ampliarlas.
  static const double maxLabelScale = 1.5;

  static const TextStyle _labelStyle = TextStyle(
    fontSize: 32,
    fontFamily: 'MetronicProBold',
    fontWeight: FontWeight.bold,
    color: Colors.white,
    shadows: [Shadow(blurRadius: 8, color: Colors.black)],
  );

  final double devicePixelRatio;
  final TextScaler textScaler;
  final double sparkScale;

  /// En blanco: el color se aplica al dibujar cada una.
  late final ui.Image sparkAtlas;
  final List<SparkSprite> trails = [];
  final List<SparkSprite> heads = [];
  final Map<String, LabelSprite> _labels = {};

  bool matches(double devicePixelRatio, TextScaler textScaler) =>
      this.devicePixelRatio == devicePixelRatio &&
      this.textScaler == textScaler;

  LabelSprite label(String text) => _labels[text] ??= _buildLabel(text);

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

  LabelSprite _buildLabel(String text) {
    const shadowMargin = 16.0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: _labelStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final textSize = painter.size;
    final size = Size(
      textSize.width + shadowMargin * 2,
      textSize.height + shadowMargin * 2,
    );
    final resolution = devicePixelRatio * maxLabelScale;
    final recorder = ui.PictureRecorder();
    painter.paint(
      Canvas(recorder)..scale(resolution),
      const Offset(shadowMargin, shadowMargin),
    );
    painter.dispose();
    return (
      image: _toImage(recorder, size * resolution),
      size: size,
      textSize: textSize,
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
    for (final label in _labels.values) {
      label.image.dispose();
    }
  }
}
