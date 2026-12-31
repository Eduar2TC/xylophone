import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/providers/falling_notes_provider.dart';
import 'package:xylophone/ui/screens/xylophone_screen/custom_widgets/widget_effects/bar_vibration.dart';

/// Dibuja sobre una barra las notas que caen hacia su círculo y avisa de si se
/// acertaron.
class FallingNotesLane extends StatelessWidget {
  const FallingNotesLane({
    super.key,
    required this.sound,
    required this.targetInset,
    required this.vibration,
    required this.child,
  });

  final int sound;

  /// Distancia del centro del círculo al final de la barra.
  final double targetInset;

  /// Lo dibujado se mueve con la barra.
  final BarVibration vibration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isActive =
        context.select<FallingNotesProvider, bool>((game) => game.isActive);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (isActive)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _LanePainter(
                    game: context.read<FallingNotesProvider>(),
                    sound: sound,
                    targetInset: targetInset,
                    vibration: vibration,
                    ringColor: Theme.of(context).iconTheme.color ?? Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LanePainter extends CustomPainter {
  _LanePainter({
    required this.game,
    required this.sound,
    required this.targetInset,
    required this.vibration,
    required this.ringColor,
  })  : elapsed = game.elapsed,
        super(repaint: Listenable.merge([game.elapsed, vibration]));

  static const double _maxRadius = 13;
  static const Color _hitColor = Color(0xff2e7d32);
  static const Color _missColor = Color(0xffb00020);

  final FallingNotesProvider game;
  final ValueListenable<Duration> elapsed;
  final int sound;
  final double targetInset;
  final BarVibration vibration;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(_maxRadius, size.height / 2 - 2);
    if (radius <= 0) return;
    final y = size.height / 2;
    final targetX = size.width - targetInset;
    final target = Offset(targetX, y + vibration.offsetAt(targetX, size));
    final feedback = game.feedbackFor(sound);
    // De 1, recién mostrado, a 0.
    final strength = feedback == null
        ? 0.0
        : 1 -
            (elapsed.value - feedback.at).inMicroseconds /
                FallingNotesProvider.feedbackDuration.inMicroseconds;

    if (feedback != null) {
      canvas.drawPath(
        vibration.outline(size),
        Paint()
          ..color = feedback.isHit
              ? Colors.white.withValues(alpha: 0.6 * strength)
              : _missColor.withValues(alpha: 0.9 * strength),
      );
    }

    canvas.drawCircle(
      target,
      radius + 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ringColor,
    );

    // De la última a la primera: la más próxima al círculo queda encima.
    for (final note in game.notesFor(sound).toList().reversed) {
      if (note.isResolved) continue;
      final remaining = (note.due - elapsed.value).inMicroseconds;
      final progress =
          1 - remaining / FallingNotesProvider.travel.inMicroseconds;
      if (progress < 0) continue;
      // Aparece poco a poco y, si nadie la toca, se desvanece en el círculo.
      final late =
          -remaining / FallingNotesProvider.tolerance.inMicroseconds;
      final opacity =
          (late > 0 ? 1 - late : progress / 0.1).clamp(0.0, 1.0).toDouble();
      final x = radius + (targetX - radius) * math.min(progress, 1);
      final center = Offset(x, y + vibration.offsetAt(x, size));
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
      canvas.drawCircle(
        center,
        radius - 1.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.black.withValues(alpha: opacity * 0.75),
      );
    }

    if (feedback != null) {
      _paintBadge(
        canvas,
        target,
        radius + 2,
        isHit: feedback.isHit,
        // Se ve entero la primera mitad y luego se desvanece.
        opacity: math.min(1, strength * 2),
      );
    }
  }

  /// Un ✓ o una ✗: el color solo no se distinguiría en las barras rojas y verdes.
  void _paintBadge(
    Canvas canvas,
    Offset center,
    double radius, {
    required bool isHit,
    required double opacity,
  }) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = (isHit ? _hitColor : _missColor).withValues(alpha: opacity),
    );
    final white = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withValues(alpha: opacity);
    canvas.drawCircle(center, radius, white);

    Offset at(double x, double y) => center + Offset(x, y) * radius;
    final symbol = isHit
        ? (Path()
          ..addPolygon([at(-0.45, 0.05), at(-0.1, 0.4), at(0.5, -0.35)], false))
        : (Path()
          ..addPolygon([at(-0.38, -0.38), at(0.38, 0.38)], false)
          ..addPolygon([at(0.38, -0.38), at(-0.38, 0.38)], false));
    canvas.drawPath(symbol, white);
  }

  @override
  bool shouldRepaint(_LanePainter oldDelegate) =>
      oldDelegate.game != game ||
      oldDelegate.sound != sound ||
      oldDelegate.targetInset != targetInset ||
      oldDelegate.vibration != vibration ||
      oldDelegate.ringColor != ringColor;
}
