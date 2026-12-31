import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/effect_sprites.dart';

/// Dibuja sobre [child] las notas musicales y chispas que salen al tocar las notas.
///
/// Todas comparten una capa y un reloj, y se pintan con imágenes ya preparadas
/// ([EffectSprites]): desenfocar cada una en cada fotograma colapsaba la tarjeta gráfica al arrastrar los dedos.
class TouchEffects extends StatefulWidget {
  const TouchEffects({super.key, required this.child});

  /// Más notas musicales a la vez se amontonan y tapan las barras.
  static const int maxMusicNotes = 20;

  final Widget child;

  static TouchEffectsState of(BuildContext context) =>
      context.findAncestorStateOfType<TouchEffectsState>()!;

  @override
  State<TouchEffects> createState() => TouchEffectsState();
}

class TouchEffectsState extends State<TouchEffects>
    with SingleTickerProviderStateMixin {
  final math.Random _random = math.Random();
  final List<_MusicNote> _musicNotes = [];
  final List<_SparkBurst> _bursts = [];
  final ValueNotifier<int> _frame = ValueNotifier(0);
  late final Ticker _ticker = createTicker(_onTick);
  EffectSprites? _sprites;

  /// Colores de las notas musicales que se están mostrando, de la más antigua a
  /// la más reciente.
  @visibleForTesting
  Iterable<Color> get activeMusicNotes => _musicNotes.map((note) => note.color);

  @visibleForTesting
  int get activeBursts => _bursts.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    if (_sprites?.devicePixelRatio == devicePixelRatio) return;
    _sprites?.dispose();
    _sprites = EffectSprites(devicePixelRatio: devicePixelRatio);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _sprites?.dispose();
    super.dispose();
  }

  void showMusicNote(Offset globalPosition, Color color) {
    if (_musicNotes.length == TouchEffects.maxMusicNotes) {
      _musicNotes.removeAt(0);
    }
    _musicNotes.add(_MusicNote(
      origin: _toLocal(globalPosition),
      color: color,
      sprite: _random.nextInt(_sprites!.musicNotes.length),
      drift: (_random.nextDouble() - 0.5) * 200,
      tilt: (_random.nextDouble() - 0.5) * 0.9,
    ));
    _start();
  }

  void showSparks(Offset globalPosition, Color color) {
    _bursts.add(_SparkBurst(
      origin: _toLocal(globalPosition),
      color: color,
      random: _random,
    ));
    _start();
  }

  Offset _toLocal(Offset globalPosition) =>
      (context.findRenderObject()! as RenderBox).globalToLocal(globalPosition);

  void _start() {
    if (!_ticker.isActive) _ticker.start();
  }

  void _onTick(Duration elapsed) {
    _musicNotes.removeWhere((note) => note.advance(elapsed));
    _bursts.removeWhere((burst) => burst.advance(elapsed));
    if (_musicNotes.isEmpty && _bursts.isEmpty) _ticker.stop();
    _frame.value++;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          // Decorativa: no debe capturar los toques dirigidos a las notas.
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _EffectsPainter(
                  musicNotes: _musicNotes,
                  bursts: _bursts,
                  sprites: _sprites!,
                  repaint: _frame,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Un efecto con duración fija que empieza en su primer fotograma.
abstract class _Effect {
  _Effect(this.duration);

  final Duration duration;
  Duration? _start;

  /// De 0 a 1.
  double progress = 0;

  /// Devuelve true cuando ha terminado.
  bool advance(Duration elapsed) {
    final start = _start ??= elapsed;
    progress = ((elapsed - start).inMicroseconds / duration.inMicroseconds)
        .clamp(0.0, 1.0);
    return progress >= 1;
  }
}

class _MusicNote extends _Effect {
  _MusicNote({
    required this.origin,
    required this.color,
    required this.sprite,
    required this.drift,
    required this.tilt,
  })  : tint = Color.lerp(color, Colors.white, 0.65)!,
        super(const Duration(milliseconds: 900));

  final Offset origin;

  /// El de la barra. Se pinta más claro ([tint]) para que destaque sobre ella.
  final Color color;
  final Color tint;
  final int sprite;

  /// Desplazamiento horizontal al final de la animación.
  final double drift;
  final double tilt;

  Offset get center =>
      origin + Offset(drift, -120) * Curves.easeOut.transform(progress);

  /// Se desvanece en la segunda mitad.
  double get opacity => 1 - (progress * 2 - 1).clamp(0.0, 1.0);

  /// Crece hasta la mitad y luego encoge.
  double get scale => progress < 0.5
      ? ui.lerpDouble(0.2, EffectSprites.maxMusicNoteScale,
          Curves.easeOut.transform(progress * 2))!
      : ui.lerpDouble(EffectSprites.maxMusicNoteScale, 0.2,
          Curves.easeIn.transform(progress * 2 - 1))!;
}

typedef _Spark = ({double angle, double speed, double bend, int sprite});

class _SparkBurst extends _Effect {
  _SparkBurst({
    required this.origin,
    required this.color,
    required math.Random random,
  })  : headColor = Color.lerp(color, Colors.white, 0.6)!,
        sparks = [
          for (int i = 0; i < 12; i++)
            (
              angle: random.nextDouble() * math.pi * 2,
              speed: 0.5 + random.nextDouble(),
              bend: (random.nextDouble() - 0.5) * 0.4,
              sprite: random.nextInt(EffectSprites.sparkCount),
            ),
        ],
        super(const Duration(milliseconds: 700));

  static const double maxDistance = 90;

  final Offset origin;
  final Color color;
  final Color headColor;
  final List<_Spark> sparks;

  /// Se apaga en el último 40 % de la animación.
  double get opacity => 1 - ((progress - 0.6) / 0.4).clamp(0.0, 1.0);
}

class _EffectsPainter extends CustomPainter {
  _EffectsPainter({
    required this.musicNotes,
    required this.bursts,
    required this.sprites,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final List<_MusicNote> musicNotes;
  final List<_SparkBurst> bursts;
  final EffectSprites sprites;

  @override
  void paint(Canvas canvas, Size size) {
    if (bursts.isNotEmpty) _paintSparks(canvas);
    if (musicNotes.isNotEmpty) _paintMusicNotes(canvas);
  }

  /// Todas las chispas se dibujan en una sola operación.
  void _paintSparks(Canvas canvas) {
    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final colors = <Color>[];
    final scale = sprites.sparkScale;
    final spriteScale = 1 / sprites.devicePixelRatio;

    for (final burst in bursts) {
      final progress = burst.progress;
      final distance = _SparkBurst.maxDistance *
          Curves.easeOut.transform(progress) *
          scale;
      final gravity =
          _SparkBurst.maxDistance * 0.4 * progress * progress * scale;
      final color = burst.color.withValues(alpha: burst.opacity);
      final headColor = burst.headColor.withValues(alpha: burst.opacity);

      for (final spark in burst.sparks) {
        final angle = spark.angle + spark.bend * progress;
        final tip = burst.origin +
            Offset.fromDirection(angle, distance * spark.speed) +
            Offset(0, gravity);
        for (final (sprite, tint) in [
          (sprites.trails[spark.sprite], color),
          (sprites.heads[spark.sprite], headColor),
        ]) {
          transforms.add(RSTransform.fromComponents(
            rotation: angle,
            scale: spriteScale,
            anchorX: sprite.anchor.dx,
            anchorY: sprite.anchor.dy,
            translateX: tip.dx,
            translateY: tip.dy,
          ));
          rects.add(sprite.rect);
          colors.add(tint);
        }
      }
    }
    canvas.drawAtlas(
      sprites.sparkAtlas,
      transforms,
      rects,
      colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  /// También en una sola operación.
  void _paintMusicNotes(Canvas canvas) {
    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final colors = <Color>[];
    final resolution =
        sprites.devicePixelRatio * EffectSprites.maxMusicNoteScale;

    for (final note in musicNotes) {
      final rect = sprites.musicNotes[note.sprite];
      final center = note.center;
      transforms.add(RSTransform.fromComponents(
        rotation: note.tilt * note.progress,
        scale: note.scale / resolution,
        anchorX: rect.width / 2,
        anchorY: rect.height / 2,
        translateX: center.dx,
        translateY: center.dy,
      ));
      rects.add(rect);
      colors.add(note.tint.withValues(alpha: note.opacity));
    }
    canvas.drawAtlas(
      sprites.musicNoteAtlas,
      transforms,
      rects,
      colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_EffectsPainter oldDelegate) =>
      oldDelegate.sprites != sprites;
}
