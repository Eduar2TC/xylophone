import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/effect_sprites.dart';

/// Dibuja sobre [child] las letras y chispas que salen al tocar las notas.
///
/// Todas comparten una capa y un reloj, y se pintan con imágenes ya preparadas
/// ([EffectSprites]): desenfocar cada chispa y cada letra en cada fotograma
/// colapsaba la tarjeta gráfica al arrastrar los dedos.
class TouchEffects extends StatefulWidget {
  const TouchEffects({super.key, required this.child});

  /// Más letras a la vez se amontonan y no se pueden leer.
  static const int maxLabels = 20;

  final Widget child;

  static TouchEffectsState of(BuildContext context) =>
      context.findAncestorStateOfType<TouchEffectsState>()!;

  @override
  State<TouchEffects> createState() => TouchEffectsState();
}

class TouchEffectsState extends State<TouchEffects>
    with SingleTickerProviderStateMixin {
  final math.Random _random = math.Random();
  final List<_Label> _labels = [];
  final List<_SparkBurst> _bursts = [];
  final ValueNotifier<int> _frame = ValueNotifier(0);
  late final Ticker _ticker = createTicker(_onTick);
  EffectSprites? _sprites;

  /// Letras que se están mostrando, de la más antigua a la más reciente.
  @visibleForTesting
  Iterable<String> get activeLabels => _labels.map((label) => label.text);

  @visibleForTesting
  int get activeBursts => _bursts.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    if (_sprites?.matches(devicePixelRatio, textScaler) ?? false) return;
    _sprites?.dispose();
    _sprites = EffectSprites(
      devicePixelRatio: devicePixelRatio,
      textScaler: textScaler,
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    _sprites?.dispose();
    super.dispose();
  }

  void showLabel(Offset globalPosition, String text) {
    if (_labels.length == TouchEffects.maxLabels) _labels.removeAt(0);
    _labels.add(_Label(
      origin: _toLocal(globalPosition),
      text: text,
      drift: (_random.nextDouble() - 0.5) * 200,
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
    _labels.removeWhere((label) => label.advance(elapsed));
    _bursts.removeWhere((burst) => burst.advance(elapsed));
    if (_labels.isEmpty && _bursts.isEmpty) _ticker.stop();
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
                  labels: _labels,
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

class _Label extends _Effect {
  _Label({required this.origin, required this.text, required this.drift})
      : super(const Duration(milliseconds: 900));

  final Offset origin;
  final String text;

  /// Desplazamiento horizontal al final de la animación.
  final double drift;

  Offset get offset =>
      origin + Offset(drift, -120) * Curves.easeOut.transform(progress);

  double get opacity => 1 - Curves.easeIn.transform(progress);

  /// Crece hasta la mitad y luego encoge.
  double get scale => progress < 0.5
      ? ui.lerpDouble(0.2, EffectSprites.maxLabelScale,
          Curves.easeOut.transform(progress * 2))!
      : ui.lerpDouble(EffectSprites.maxLabelScale, 0.2,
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
    required this.labels,
    required this.bursts,
    required this.sprites,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final List<_Label> labels;
  final List<_SparkBurst> bursts;
  final EffectSprites sprites;

  @override
  void paint(Canvas canvas, Size size) {
    if (bursts.isNotEmpty) _paintSparks(canvas);
    for (final label in labels) {
      _paintLabel(canvas, label);
    }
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

  void _paintLabel(Canvas canvas, _Label label) {
    final sprite = sprites.label(label.text);
    canvas.drawImageRect(
      sprite.image,
      Offset.zero &
          Size(sprite.image.width.toDouble(), sprite.image.height.toDouble()),
      Rect.fromCenter(
        center: label.offset + sprite.textSize.center(Offset.zero),
        width: sprite.size.width * label.scale,
        height: sprite.size.height * label.scale,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: label.opacity)
        ..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_EffectsPainter oldDelegate) =>
      oldDelegate.sprites != sprites;
}
