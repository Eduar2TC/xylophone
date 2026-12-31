import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Entrada de las barras al abrir la app: crecen desde el lateral una detrás
/// de otra, de la más grave a la más aguda, y cada una vibra al llegar.
class BarsEntrance implements Listenable {
  BarsEntrance({required TickerProvider vsync, required this.count})
      : _controller = AnimationController(vsync: vsync, duration: _total);

  /// Con más barras salen más seguidas, para que siempre dure lo mismo.
  static const Duration _total = Duration(milliseconds: 650);
  static const Duration _bar = Duration(milliseconds: 320);

  /// Cuánto se pasa de largo antes de volver a su sitio (un 4 %).
  static const double _overshoot = 1;

  final AnimationController _controller;

  /// Barras que se ven.
  int count;

  bool get isCompleted => _controller.isCompleted;

  TickerFuture start() => _controller.forward();

  void dispose() => _controller.dispose();

  @override
  void addListener(VoidCallback listener) => _controller.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _controller.removeListener(listener);

  /// De 0, cuando empieza a salir la barra [sound], a 1.
  double _progressOf(int sound) {
    if (isCompleted || sound > count) return 1;
    final bar = _bar.inMilliseconds / _total.inMilliseconds;
    final delay = (1 - bar) * (sound - 1) / math.max(1, count - 1);
    return ((_controller.value - delay) / bar).clamp(0.0, 1.0);
  }

  /// Parte del largo de la barra [sound] que ya se ve. Pasa un poco de 1.
  double lengthOf(int sound) {
    final t = _progressOf(sound) - 1;
    return 1 + (_overshoot + 1) * t * t * t + _overshoot * t * t;
  }

  /// Si la barra [sound] ya frenó.
  bool hasArrived(int sound) => _progressOf(sound) >= 0.65;
}

/// Alarga [child] desde la izquierda. No cambia el tamaño de este widget, así
/// que la nota se puede tocar desde el primer momento.
class GrowingBar extends StatelessWidget {
  const GrowingBar({
    super.key,
    required this.entrance,
    required this.sound,
    required this.child,
  });

  final BarsEntrance entrance;
  final int sound;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
        delegate: _GrowthLayout(entrance: entrance, sound: sound),
        child: child,
      );
}

class _GrowthLayout extends SingleChildLayoutDelegate {
  _GrowthLayout({required this.entrance, required this.sound})
      : super(relayout: entrance);

  /// Más corta no cabe su contenido. Hasta llegar a este largo sale entera de
  /// detrás del lateral.
  static const double _minWidth = 80;

  final BarsEntrance entrance;
  final int sound;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final length = constraints.maxWidth * entrance.lengthOf(sound);
    return BoxConstraints.tightFor(
      width: math.max(math.min(_minWidth, constraints.maxWidth), length),
      height: constraints.maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Offset(size.width * entrance.lengthOf(sound) - childSize.width, 0);

  @override
  bool shouldRelayout(_GrowthLayout oldDelegate) =>
      oldDelegate.entrance != entrance || oldDelegate.sound != sound;
}
