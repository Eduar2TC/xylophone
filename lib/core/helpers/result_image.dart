import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xylophone/core/constants/melodies.dart';
import 'package:xylophone/core/helpers/star_records.dart';

/// Imagen para compartir el resultado de una melodía: un tramo de sus notas cae
/// sobre el xilófono, así que cada canción deja un dibujo distinto.
class ResultImage {
  const ResultImage({
    required this.melody,
    required this.title,
    required this.modeName,
    required this.mistakes,
    required this.challenge,
    required this.appName,
    required this.stars,
    required this.noteColors,
  });

  static const Size size = Size(1080, 1350);
  static const String _logoAsset = 'assets/branding/splash.png';

  static const double _margin = 64;

  /// Donde las notas llegan a las barras.
  static const double _barsTop = 930;
  static const double _notesTop = 510;
  static const double _noteGap = 8;

  /// Separación entre la nota que está llegando y su barra.
  static const double _firstNoteGap = 24;

  static const Color _background = Color(0xff18181e);
  static const Color _chipColor = Color(0xff363742);
  static const Color _starColor = Color(0xffffc107);
  static const Color _missingStarColor = Color(0xff4a4a54);
  static const Color _onStarColor = Color(0xff1e1c14);

  static const List<({Offset center, double radius, double tilt})> _stars = [
    (center: Offset(330, 200), radius: 92, tilt: -0.2),
    (center: Offset(540, 170), radius: 120, tilt: 0),
    (center: Offset(750, 200), radius: 92, tilt: 0.2),
  ];

  final Melody melody;
  final String title;
  final String modeName;

  /// Los fallos, ya en forma de texto.
  final String mistakes;

  /// Invita a quien recibe la imagen a probar la app.
  final String challenge;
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
    _paintLight(canvas, const Offset(540, 200), 620,
        _starColor.withValues(alpha: 0.1 * stars));
    _paintLight(canvas, const Offset(540, 1060), 720, const Color(0x8c3a4a86));
    _paintConfetti(canvas);
    _paintStars(canvas);
    _paintText(canvas, title, const Offset(540, 372), 72, maxWidth: 952);
    _paintChips(canvas);
    _paintXylophone(canvas);
    _paintFooter(canvas, logo);
  }

  void _paintLight(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [color, color.withValues(alpha: 0)],
        ),
    );
  }

  /// Más confeti cuantas más estrellas, siempre en el mismo sitio.
  void _paintConfetti(Canvas canvas) {
    final random = math.Random(melody.index * maxStars + stars);
    final colors = noteColors.values.toList();
    var left = const [0, 14, 30, 60][stars];
    while (left > 0) {
      final position = Offset(
        50 + random.nextDouble() * 980,
        30 + random.nextDouble() * 275,
      );
      final length = 8 + random.nextDouble() * 14;
      final color = colors[random.nextInt(colors.length)];
      final angle = random.nextDouble() * math.pi;
      final isOnStar = _stars.any(
          (star) => (star.center - position).distance < star.radius + 26);
      if (isOnStar) continue;
      final half = Offset.fromDirection(angle, length / 2);
      canvas.drawLine(
        position - half,
        position + half,
        Paint()
          ..color = color
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round,
      );
      left--;
    }
  }

  void _paintStars(Canvas canvas) {
    for (final (i, star) in _stars.indexed) {
      final path = Path()
        ..addPolygon([
          for (int point = 0; point < 10; point++)
            star.center +
                Offset.fromDirection(
                  star.tilt - math.pi / 2 + point * math.pi / 5,
                  point.isEven ? star.radius : star.radius * 0.52,
                ),
        ], true);
      final isEarned = i < stars;
      if (isEarned) {
        canvas.drawPath(
          path,
          Paint()
            ..color = _starColor.withValues(alpha: 0.6)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
        );
      }
      final paint = Paint()
        ..color = isEarned ? _starColor : _missingStarColor
        ..strokeWidth = 20
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, paint);
      // El borde redondea las puntas.
      canvas.drawPath(path, paint..style = PaintingStyle.stroke);
    }
  }

  void _paintChips(Canvas canvas) {
    const gap = 18.0;
    final texts = [
      for (final text in [modeName, mistakes])
        _textPainter(text, 32, color: const Color(0xffe1e2e8)),
    ];
    final widths = [for (final text in texts) text.width + 52];
    var left = (size.width - widths[0] - widths[1] - gap) / 2;
    for (final (i, text) in texts.indexed) {
      final chip = Rect.fromLTWH(left, 422, widths[i], 58);
      canvas.drawRRect(
        RRect.fromRectAndRadius(chip, const Radius.circular(29)),
        Paint()..color = _chipColor,
      );
      text.paint(canvas, chip.center - text.size.center(Offset.zero));
      text.dispose();
      left += widths[i] + gap;
    }
  }

  void _paintXylophone(Canvas canvas) {
    final count = melody.minimumRange.count;
    final column = math.min(140.0, (size.width - 2 * _margin + 16) / count);
    final barWidth = column - 16;
    double centerOf(int sound) =>
        size.width / 2 + (sound - (count + 1) / 2) * column;

    for (int sound = 1; sound <= count; sound++) {
      canvas.drawRect(
        Rect.fromLTRB(centerOf(sound) - 1, _notesTop, centerOf(sound) + 1,
            _barsTop),
        Paint()..color = Colors.white.withValues(alpha: 0.07),
      );
    }
    final notes = _mostVariedNotes();
    _paintFallingNotes(canvas, notes, centerOf, barWidth * 0.8);

    RRect barOf(int sound) => RRect.fromRectAndRadius(
          Rect.fromLTWH(
            centerOf(sound) - barWidth / 2,
            _barsTop,
            barWidth,
            ui.lerpDouble(262, 160, (sound - 1) / (count - 1))!,
          ),
          Radius.circular(math.min(barWidth / 2, 48)),
        );
    final struck = notes.first.sound;
    // Antes que las barras, para no manchar las de al lado.
    canvas.drawRRect(
      barOf(struck),
      Paint()
        ..color = noteColors[struck]!
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    for (int sound = 1; sound <= count; sound++) {
      final bar = barOf(sound);
      canvas.drawRRect(bar, Paint()..color = noteColors[sound]!);
      for (final y in [bar.top + 34, bar.bottom - 34]) {
        canvas.drawCircle(
            Offset(centerOf(sound), y), 11, Paint()..color = _background);
      }
    }
    _paintImpact(
      canvas,
      Offset(centerOf(struck), _barsTop - 6),
      barWidth / 2,
      Color.lerp(noteColors[struck], Colors.white, 0.6)!,
    );
  }

  /// Alto de un pulso, para que las notas más cortas no queden muy finas.
  double get _beatHeight {
    const minNoteHeight = 14.0;
    final shortest = melody.notes.map((note) => note.beats).reduce(math.min);
    return math.max(30.0, (minNoteHeight + _noteGap) / shortest);
  }

  /// El tramo que cabe en la imagen y usa más notas distintas. Si hay varios,
  /// el primero.
  List<MelodyNote> _mostVariedNotes() {
    const height = _barsTop - _firstNoteGap - _notesTop;
    var best = const <MelodyNote>[];
    var bestCount = 0;
    for (int start = 0; start < melody.notes.length; start++) {
      var left = height;
      final notes = melody.notes.skip(start).takeWhile((note) {
        left -= note.beats * _beatHeight;
        return left >= -_noteGap;
      }).toList();
      final count = notes.map((note) => note.sound).toSet().length;
      if (count > bestCount) {
        best = notes;
        bestCount = count;
      }
    }
    return best;
  }

  /// La primera nota está llegando a su barra y las demás vienen detrás, cada
  /// vez más tenues.
  void _paintFallingNotes(
    Canvas canvas,
    List<MelodyNote> notes,
    double Function(int sound) centerOf,
    double width,
  ) {
    const fadeLength = 240.0;
    var bottom = _barsTop - _firstNoteGap;
    for (final note in notes) {
      final top = bottom - note.beats * _beatHeight + _noteGap;
      final opacity =
          ((bottom - _notesTop) / fadeLength).clamp(0.2, 1.0).toDouble();
      canvas.drawRRect(
        RRect.fromLTRBR(
          centerOf(note.sound) - width / 2,
          top,
          centerOf(note.sound) + width / 2,
          bottom,
          const Radius.circular(11),
        ),
        Paint()..color = noteColors[note.sound]!.withValues(alpha: opacity),
      );
      bottom = top - _noteGap;
    }
  }

  /// Chispas a los dos lados de la barra que suena.
  void _paintImpact(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (final angle in const [0.12, 0.45, 0.8]) {
      for (final direction in [-angle, angle - math.pi]) {
        canvas.drawLine(
          center + Offset.fromDirection(direction, radius + 8),
          center + Offset.fromDirection(direction, radius + 28),
          paint,
        );
      }
    }
  }

  void _paintFooter(Canvas canvas, ui.Image logo) {
    const centerY = 1270.0;
    const logoSize = 92.0;
    canvas.drawImageRect(
      logo,
      Offset.zero & Size(logo.width.toDouble(), logo.height.toDouble()),
      const Rect.fromLTWH(_margin, centerY - logoSize / 2, logoSize, logoSize),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final name = _textPainter(appName, 46);
    const nameLeft = _margin + logoSize + 20;
    name.paint(canvas, Offset(nameLeft, centerY - name.height / 2));

    const padding = 34.0;
    final right = size.width - _margin;
    final text = _textPainter(
      challenge,
      38,
      color: _onStarColor,
      maxWidth: right - nameLeft - name.width - 40 - 2 * padding,
    );
    final button = Rect.fromLTRB(
        right - text.width - 2 * padding, centerY - 38, right, centerY + 38);
    canvas.drawRRect(
      RRect.fromRectAndRadius(button, const Radius.circular(38)),
      Paint()..color = _starColor,
    );
    text.paint(canvas, button.center - text.size.center(Offset.zero));
    name.dispose();
    text.dispose();
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize, {
    required double maxWidth,
  }) {
    final painter = _textPainter(text, fontSize, maxWidth: maxWidth);
    painter.paint(canvas, center - painter.size.center(Offset.zero));
    painter.dispose();
  }

  /// Se reduce si no cabe en [maxWidth].
  TextPainter _textPainter(
    String text,
    double fontSize, {
    Color color = Colors.white,
    double maxWidth = double.infinity,
  }) {
    TextPainter build(double fontSize) => TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: 'Saira',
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
