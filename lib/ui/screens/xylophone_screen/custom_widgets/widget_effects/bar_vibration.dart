import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:xylophone/core/constants/notes_constants.dart';

/// Vibración de una barra al golpearla, como la de una lámina apoyada en dos
/// soportes: el centro y las puntas se doblan en sentidos opuestos, los apoyos
/// casi no se mueven y todo se apaga a la vez que el sonido.
///
/// Una lámina de verdad vibra cientos de veces por segundo y apenas se mueve:
/// aquí va más lenta y exagerada para que se pueda ver.
class BarVibration implements Listenable {
  BarVibration({required int sound, required TickerProvider vsync})
      : _pitch = (sound - 1) / (noteList.length - 1),
        _controller = AnimationController(
          vsync: vsync,
          duration: noteFadeOut[sound - 1],
          value: 1,
        );

  /// Lo que se dobla el centro de la barra más grave, en píxeles.
  static const double _maxBend = 3;

  /// Las barras bajas se doblan menos, para no chocar con las de al lado.
  static const double _maxBendRatio = 0.045;

  final AnimationController _controller;

  /// De 0, la nota más grave, a 1, la más aguda.
  final double _pitch;

  bool get isActive => _controller.isAnimating;

  /// Golpea la barra. Si ya vibraba, vuelve a empezar con toda su fuerza.
  void strike() => _controller.forward(from: 0);

  void dispose() => _controller.dispose();

  @override
  void addListener(VoidCallback listener) => _controller.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _controller.removeListener(listener);

  /// Desplazamiento vertical ahora mismo de los puntos a distancia [x] del
  /// inicio de una barra de tamaño [size].
  double offsetAt(double x, Size size) =>
      _bend(size.height) * bendingShape(x / size.width);

  double _bend(double height) {
    final progress = _controller.value;
    if (progress == 1) return 0;
    final seconds =
        progress * _controller.duration!.inMicroseconds / Duration.microsecondsPerSecond;
    // Las agudas vibran más rápido y se mueven menos.
    final frequency = lerpDouble(8, 13, _pitch)!;
    final strength = lerpDouble(1, 0.7, _pitch)!;
    // Al terminar queda el 5 %, igual que el sonido en [noteFadeOut].
    final fade = math.exp(-3 * progress);
    return math.min(_maxBend, height * _maxBendRatio) *
        strength *
        fade *
        math.sin(2 * math.pi * frequency * seconds);
  }

  /// Forma en que se dobla una barra con los extremos libres: 1 en el centro,
  /// 0 en los apoyos (al 22 % de cada punta) y negativa en las puntas.
  /// [t] va de 0 a 1 a lo largo de la barra.
  static double bendingShape(double t) {
    // Primer modo de vibración de una viga libre (Euler-Bernoulli).
    const beta = 4.73004;
    const sigma = 0.982502;
    const center = -1.21565;
    final x = beta * t.clamp(0.0, 1.0);
    final cosh = (math.exp(x) + math.exp(-x)) / 2;
    final sinh = (math.exp(x) - math.exp(-x)) / 2;
    return (cosh + math.cos(x) - sigma * (sinh + math.sin(x))) / center;
  }

  /// Contorno de la barra, doblado como esté en este momento.
  Path outline(Size size) {
    final radius = math.min(50.0, size.shortestSide / 2);
    final bend = _bend(size.height);
    if (bend == 0) {
      return Path()
        ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ));
    }

    const cornerSteps = 10;
    const edgeSteps = 20;
    final points = <Offset>[];
    void add(double x, double y) =>
        points.add(Offset(x, y + bend * bendingShape(x / size.width)));
    void corner(Offset center, double from) {
      for (int i = 0; i <= cornerSteps; i++) {
        final angle = from + math.pi / 2 * i / cornerSteps;
        add(center.dx + radius * math.cos(angle),
            center.dy + radius * math.sin(angle));
      }
    }

    final left = radius, right = size.width - radius;
    final top = radius, bottom = size.height - radius;
    corner(Offset(left, top), math.pi);
    for (int i = 1; i < edgeSteps; i++) {
      add(lerpDouble(left, right, i / edgeSteps)!, 0);
    }
    corner(Offset(right, top), -math.pi / 2);
    corner(Offset(right, bottom), 0);
    for (int i = 1; i < edgeSteps; i++) {
      add(lerpDouble(right, left, i / edgeSteps)!, size.height);
    }
    corner(Offset(left, bottom), math.pi / 2);
    return Path()..addPolygon(points, true);
  }
}

/// Una barra que se dobla con [vibration], con [child] encima.
///
/// Al vibrar solo se vuelve a pintar: no se reconstruye ningún widget.
class VibratingBar extends StatelessWidget {
  const VibratingBar({
    super.key,
    required this.vibration,
    required this.color,
    required this.contentInset,
    required this.child,
  });

  final BarVibration vibration;
  final Color color;

  /// Distancia de cada extremo a la que está el contenido. Como la barra se
  /// dobla de forma simétrica, el nombre y el círculo se mueven a la par.
  final double contentInset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BarPainter(vibration: vibration, color: color),
      child: Flow.unwrapped(
        clipBehavior: Clip.none,
        delegate: _ContentDelegate(vibration: vibration, inset: contentInset),
        children: [child],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.vibration, required this.color})
      : super(repaint: vibration);

  final BarVibration vibration;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawPath(vibration.outline(size), Paint()..color = color);

  @override
  bool shouldRepaint(_BarPainter oldDelegate) =>
      oldDelegate.vibration != vibration || oldDelegate.color != color;
}

class _ContentDelegate extends FlowDelegate {
  _ContentDelegate({required this.vibration, required this.inset})
      : super(repaint: vibration);

  final BarVibration vibration;
  final double inset;

  @override
  void paintChildren(FlowPaintingContext context) => context.paintChild(
        0,
        transform: Matrix4.translationValues(
          0,
          vibration.offsetAt(inset, context.size),
          0,
        ),
      );

  @override
  bool shouldRepaint(_ContentDelegate oldDelegate) =>
      oldDelegate.vibration != vibration || oldDelegate.inset != inset;
}
