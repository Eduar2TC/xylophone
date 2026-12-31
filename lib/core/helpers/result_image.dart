import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/music_note_shapes.dart';
import 'package:xylophone/core/helpers/star_records.dart';

/// Imagen para compartir el resultado de una melodía. Dibuja el xilófono como
/// se ve en la app, con el tema, los colores y los nombres de notas elegidos,
/// mientras suena un tramo de la melodía.
class ResultImage {
  const ResultImage({
    required this.melody,
    required this.title,
    required this.subtitle,
    required this.challenge,
    required this.appName,
    required this.stars,
    required this.isFallingNotes,
    required this.notes,
    required this.theme,
  });

  static const Size size = Size(1080, 1350);
  static const String _iconAsset = 'assets/branding/icon.png';

  static const double _margin = 48;
  static const Color _starColor = Color(0xffffc107);
  static const Color _hitColor = Color(0xff2e7d32);

  static const Rect _screen = Rect.fromLTRB(_margin, 424, 1032, 1204);
  static const double _railWidth = 116;
  static const double _barGap = 14;
  static const double _circleRadius = 27;

  /// Distancia del centro del círculo al final de la barra.
  static const double _circleInset = 58;

  /// Donde empiezan las notas que caen, después del nombre de la barra.
  static const double _laneStart = 128;

  /// Pulsos de la melodía que se ven a la vez.
  static const double _visibleBeats = 6;

  final Melody melody;
  final String title;
  final String subtitle;

  /// Invita a quien recibe la imagen a probar la app.
  final String challenge;
  final String appName;
  final int stars;

  /// Dibuja las notas que caen; si no, la barra iluminada de "Seguir la luz".
  final bool isFallingNotes;

  /// Color y nombre de cada nota, por sonido.
  final Map<int, ({Color color, String label})> notes;
  final ThemeData theme;

  Color get _textColor => theme.textTheme.bodyLarge!.color!;
  Color get _ringColor => theme.iconTheme.color!;

  Future<Uint8List> toPng() async {
    final icon = await _loadIcon();
    final recorder = ui.PictureRecorder();
    _paint(Canvas(recorder), icon);
    final picture = recorder.endRecording();
    final image =
        await picture.toImage(size.width.toInt(), size.height.toInt());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    icon.dispose();
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }

  Future<ui.Image> _loadIcon() async {
    final data = await rootBundle.load(_iconAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }

  void _paint(Canvas canvas, ui.Image icon) {
    canvas.drawColor(theme.scaffoldBackgroundColor, BlendMode.src);
    _paintStars(canvas);
    _paintText(canvas, title, const Offset(540, 296), fontSize: 72);
    _paintText(
      canvas,
      subtitle,
      const Offset(540, 368),
      fontSize: 38,
      color: _textColor.withValues(alpha: 0.75),
      fontFamily: 'Roboto',
    );
    _paintScreen(canvas);
    _paintFooter(canvas, icon);
  }

  void _paintStars(Canvas canvas) {
    const starSize = 210.0;
    for (int i = 0; i < maxStars; i++) {
      final star = i < stars ? Icons.star_rounded : Icons.star_border_rounded;
      _paintText(
        canvas,
        String.fromCharCode(star.codePoint),
        Offset(size.width / 2 + (i - maxStars ~/ 2) * starSize, 136),
        fontSize: starSize,
        color: _starColor,
        fontFamily: star.fontFamily!,
      );
    }
  }

  /// La pantalla del xilófono, con el nombre de la app a la izquierda.
  void _paintScreen(Canvas canvas) {
    canvas.save();
    canvas.clipRRect(
        RRect.fromRectAndRadius(_screen, const Radius.circular(28)));
    canvas.drawRect(_screen, Paint()..color = theme.colorScheme.secondary);
    final rail =
        Rect.fromLTWH(_screen.left, _screen.top, _railWidth, _screen.height);
    canvas.drawRect(
        rail, Paint()..color = theme.appBarTheme.backgroundColor!);
    _paintText(canvas, appName.toUpperCase(), rail.center,
        fontSize: 64, isVertical: true);
    canvas.restore();

    final played = _mostVariedNotes();
    final struck = played.first.sound;
    for (int sound = melody.minimumRange.count; sound >= 1; sound--) {
      _paintBar(canvas, sound);
    }
    if (isFallingNotes) {
      _paintFallingNotes(canvas, played);
      _paintHit(canvas, _targetOf(struck));
      _paintMusicNote(canvas, struck, _targetOf(struck) - const Offset(120, 34));
    } else {
      _paintLight(canvas, struck);
      final sounds = {for (final note in played) note.sound};
      for (final (i, sound) in sounds.take(3).indexed) {
        // Escalonadas, para que no se amontonen en las barras finas.
        final center = _targetOf(sound) - Offset(110.0 + 150 * i, 30);
        final left = _barRect(sound).left + 170;
        _paintMusicNote(
            canvas, sound, Offset(math.max(left, center.dx), center.dy));
      }
    }
  }

  /// Más corta cuanto más aguda, con la más grave abajo.
  Rect _barRect(int sound) {
    const taper = 0.55;
    final count = melody.minimumRange.count;
    const inside = Rect.fromLTRB(_margin + _railWidth, 434, 1022, 1194);
    final slot = (inside.height + _barGap) / count;
    return Rect.fromLTWH(
      inside.left,
      inside.bottom + _barGap - slot * sound,
      inside.width - _screen.width * taper * (sound - 1) / count,
      slot - _barGap,
    );
  }

  RRect _barShape(int sound) {
    final rect = _barRect(sound);
    return RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2));
  }

  /// Centro del círculo de la barra.
  Offset _targetOf(int sound) =>
      _barRect(sound).centerRight - const Offset(_circleInset, 0);

  void _paintBar(Canvas canvas, int sound) {
    final rect = _barRect(sound);
    final note = notes[sound]!;
    canvas.drawRRect(_barShape(sound), Paint()..color = note.color);
    _paintText(
      canvas,
      note.label,
      rect.centerLeft + const Offset(68, 0),
      fontSize: 54,
      maxWidth: rect.height - 12,
      isVertical: true,
      fontFamily: 'Roboto',
    );
    canvas.drawCircle(
      _targetOf(sound),
      _circleRadius,
      Paint()..color = theme.colorScheme.secondary,
    );
    if (isFallingNotes) {
      canvas.drawCircle(
        _targetOf(sound),
        _circleRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = _ringColor,
      );
    }
  }

  /// El tramo de la melodía que usa más notas distintas. Si hay varios, el
  /// primero.
  List<MelodyNote> _mostVariedNotes() {
    var best = const <MelodyNote>[];
    var bestCount = 0;
    for (int start = 0; start < melody.notes.length; start++) {
      var beats = 0.0;
      final part = melody.notes.skip(start).takeWhile((note) {
        final isVisible = beats < _visibleBeats;
        beats += note.beats;
        return isVisible;
      }).toList();
      final count = {for (final note in part) note.sound}.length;
      if (count > bestCount) {
        best = part;
        bestCount = count;
      }
    }
    return best;
  }

  /// La primera ya llegó a su círculo y las demás van hacia el suyo.
  void _paintFallingNotes(Canvas canvas, List<MelodyNote> played) {
    var beats = played.first.beats;
    for (final note in played.skip(1)) {
      final target = _targetOf(note.sound);
      final start = _barRect(note.sound).left + _laneStart;
      final center = Offset(
        ui.lerpDouble(target.dx, start, beats / _visibleBeats)!,
        target.dy,
      );
      canvas.drawCircle(center, _circleRadius - 3, Paint()..color = Colors.white);
      canvas.drawCircle(
        center,
        _circleRadius - 6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = Colors.black.withValues(alpha: 0.75),
      );
      beats += note.beats;
    }
  }

  /// El ✓ de una nota acertada.
  void _paintHit(Canvas canvas, Offset center) {
    const radius = _circleRadius + 4;
    canvas.drawCircle(center, radius, Paint()..color = _hitColor);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white;
    canvas.drawCircle(center, radius, line);
    canvas.drawPath(
      Path()
        ..addPolygon([
          center + const Offset(-0.45, 0.05) * radius,
          center + const Offset(-0.1, 0.4) * radius,
          center + const Offset(0.5, -0.35) * radius,
        ], false),
      line,
    );
  }

  /// La barra iluminada de "Seguir la luz".
  void _paintLight(Canvas canvas, int sound) {
    final shape = _barShape(sound);
    canvas.drawRRect(
      shape,
      Paint()
        ..color = _starColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 18),
    );
    canvas.drawRRect(
      shape.deflate(4),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = _ringColor,
    );
  }

  /// Como las que salen al tocar una barra.
  void _paintMusicNote(Canvas canvas, int sound, Offset center) {
    final parts = MusicNoteShapes.all[sound % MusicNoteShapes.all.length];
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(2.6);
    canvas.translate(-MusicNoteShapes.cell / 2, -MusicNoteShapes.cell / 2);
    for (final paint in [
      Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      Paint()..color = Color.lerp(notes[sound]!.color, Colors.white, 0.65)!,
    ]) {
      for (final part in parts) {
        canvas.drawPath(part, paint);
      }
    }
    canvas.restore();
  }

  void _paintFooter(Canvas canvas, ui.Image icon) {
    const centerY = 1277.0;
    const iconSize = 96.0;
    const gap = 22.0;
    final text = _textPainter(challenge, 50,
        color: _textColor, maxWidth: size.width - 2 * _margin - iconSize - gap);
    final left = (size.width - iconSize - gap - text.width) / 2;
    final iconRect =
        Rect.fromLTWH(left, centerY - iconSize / 2, iconSize, iconSize);
    canvas.save();
    canvas.clipRRect(
        RRect.fromRectAndRadius(iconRect, const Radius.circular(22)));
    canvas.drawImageRect(
      icon,
      Offset.zero & Size(icon.width.toDouble(), icon.height.toDouble()),
      iconRect,
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
    text.paint(
        canvas, Offset(left + iconSize + gap, centerY - text.height / 2));
    text.dispose();
  }

  /// Texto centrado en [center], girado como en la app si [isVertical].
  void _paintText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    Color? color,
    double maxWidth = 984,
    bool isVertical = false,
    String fontFamily = 'Saira',
  }) {
    final painter = _textPainter(text, fontSize,
        color: color ?? _textColor, maxWidth: maxWidth, fontFamily: fontFamily);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (isVertical) canvas.rotate(-math.pi / 2);
    painter.paint(canvas, -painter.size.center(Offset.zero));
    canvas.restore();
    painter.dispose();
  }

  /// Se reduce si no cabe en [maxWidth].
  TextPainter _textPainter(
    String text,
    double fontSize, {
    required Color color,
    required double maxWidth,
    String fontFamily = 'Saira',
  }) {
    TextPainter build(double fontSize) => TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.bold,
              fontSize: fontSize,
              color: color,
            ),
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
    final painter = build(fontSize);
    if (painter.width <= maxWidth) return painter;
    final reduced = fontSize * maxWidth / painter.width;
    painter.dispose();
    return build(reduced);
  }
}
