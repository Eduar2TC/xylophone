import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/star_records.dart';

/// Imagen para compartir el resultado de una melodía. Dibuja sus notas: el
/// color dice cuál es, la altura si es aguda o grave y el largo cuánto dura.
class ResultImage {
  const ResultImage({
    required this.melody,
    required this.title,
    required this.subtitle,
    required this.appName,
    required this.stars,
    required this.noteColors,
  });

  static const Size size = Size(1080, 1350);
  static const String _logoAsset = 'assets/branding/splash.png';

  static const Color _background = Color(0xff23242a);
  static const Color _panel = Color(0xff0f0f0f);
  static const Color _starColor = Color(0xffffc107);
  static const Rect _panelRect = Rect.fromLTWH(60, 550, 960, 560);

  final Melody melody;
  final String title;
  final String subtitle;
  final String appName;
  final int stars;

  /// Color de cada nota, por sonido.
  final Map<int, Color> noteColors;

  Future<Uint8List> toPng() async {
    final logo = await _loadLogo();
    final recorder = ui.PictureRecorder();
    _paint(Canvas(recorder), logo);
    final picture = recorder.endRecording();
    final image =
        await picture.toImage(size.width.toInt(), size.height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    logo.dispose();
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<ui.Image> _loadLogo() async {
    final data = await rootBundle.load(_logoAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }

  void _paint(Canvas canvas, ui.Image logo) {
    canvas.drawColor(_background, BlendMode.src);
    _paintStars(canvas);
    _paintText(canvas, title, y: 385, fontSize: 92);
    _paintText(
      canvas,
      subtitle,
      y: 472,
      fontSize: 42,
      color: const Color(0xffa9aab3),
      fontFamily: 'Roboto',
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(_panelRect, const Radius.circular(48)),
      Paint()..color = _panel,
    );
    _paintMelody(canvas, _panelRect.deflate(48));
    _paintBrand(canvas, logo);
  }

  void _paintStars(Canvas canvas) {
    for (int i = 0; i < maxStars; i++) {
      final isMiddle = i == maxStars ~/ 2;
      final icon = i < stars ? Icons.star_rounded : Icons.star_border_rounded;
      final painter = _textPainter(
        String.fromCharCode(icon.codePoint),
        TextStyle(
          fontSize: isMiddle ? 270 : 230,
          fontFamily: icon.fontFamily,
          color: _starColor,
        ),
      );
      final center = Offset(
        size.width / 2 + (i - maxStars ~/ 2) * 215,
        isMiddle ? 172 : 200,
      );
      painter.paint(canvas, center - painter.size.center(Offset.zero));
      painter.dispose();
    }
  }

  /// Reparte la melodía en filas y la centra en [area].
  void _paintMelody(Canvas canvas, Rect area) {
    const noteGap = 6.0;
    final rows = _splitInRows(area.width, noteGap);
    final rowGap = rows.length > 2 ? 28.0 : 48.0;
    final thickness = rows.length > 2 ? 24.0 : 32.0;

    final sounds = melody.notes.map((note) => note.sound);
    final lowest = sounds.reduce(math.min);
    final steps = math.max(1, sounds.reduce(math.max) - lowest);
    final maxHeight =
        (area.height - rowGap * (rows.length - 1)) / rows.length;
    final step = math.min(34.0, (maxHeight - thickness) / steps);
    final rowHeight = step * steps + thickness;
    final totalHeight =
        rowHeight * rows.length + rowGap * (rows.length - 1);

    var bottom = area.center.dy - totalHeight / 2 + rowHeight;
    for (final row in rows) {
      final beatWidth = area.width / _beatsOf(row);
      var x = area.left;
      for (final note in row) {
        final width = note.beats * beatWidth;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              x,
              bottom - thickness - (note.sound - lowest) * step,
              width - noteGap,
              thickness,
            ),
            Radius.circular(thickness / 2),
          ),
          Paint()..color = noteColors[note.sound]!,
        );
        x += width;
      }
      bottom += rowHeight + rowGap;
    }
  }

  double _beatsOf(Iterable<MelodyNote> notes) =>
      notes.fold(0, (sum, note) => sum + note.beats);

  /// Usa dos filas, o más si las notas cortas quedarían demasiado finas.
  List<List<MelodyNote>> _splitInRows(double width, double noteGap) {
    const minNoteWidth = 18.0;
    const maxRows = 4;
    final total = _beatsOf(melody.notes);
    final shortest = melody.notes.map((note) => note.beats).reduce(math.min);
    var count = 2;
    while (count < maxRows &&
        shortest * width * count / total - noteGap < minNoteWidth) {
      count++;
    }

    final rows = [for (int i = 0; i < count; i++) <MelodyNote>[]];
    var beats = 0.0;
    for (final note in melody.notes) {
      rows[(beats * count / total).floor()].add(note);
      beats += note.beats;
    }
    return rows;
  }

  void _paintBrand(Canvas canvas, ui.Image logo) {
    const logoSize = 130.0;
    const gap = 24.0;
    final name = _textPainter(
      appName.toUpperCase(),
      const TextStyle(fontSize: 56, fontFamily: 'MetronicProBold'),
    );
    final left = (size.width - logoSize - gap - name.width) / 2;
    const centerY = 1230.0;
    canvas.drawImageRect(
      logo,
      Offset.zero & Size(logo.width.toDouble(), logo.height.toDouble()),
      Rect.fromLTWH(left, centerY - logoSize / 2, logoSize, logoSize),
      Paint()..filterQuality = FilterQuality.medium,
    );
    name.paint(
      canvas,
      Offset(left + logoSize + gap, centerY - name.height / 2),
    );
    name.dispose();
  }

  /// Texto centrado en [y]. Se reduce si no cabe a lo ancho.
  void _paintText(
    Canvas canvas,
    String text, {
    required double y,
    required double fontSize,
    Color color = Colors.white,
    String fontFamily = 'MetronicProBold',
  }) {
    TextPainter build(double fontSize) => _textPainter(
          text,
          TextStyle(fontSize: fontSize, color: color, fontFamily: fontFamily),
        );
    var painter = build(fontSize);
    final maxWidth = _panelRect.width;
    if (painter.width > maxWidth) {
      final reduced = fontSize * maxWidth / painter.width;
      painter.dispose();
      painter = build(reduced);
    }
    painter.paint(
      canvas,
      Offset((size.width - painter.width) / 2, y - painter.height / 2),
    );
    painter.dispose();
  }

  TextPainter _textPainter(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
}
