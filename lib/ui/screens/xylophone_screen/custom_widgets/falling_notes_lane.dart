import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/providers/falling_notes_provider.dart';

/// Dibuja sobre una barra las notas que caen hacia su círculo.
class FallingNotesLane extends StatelessWidget {
  const FallingNotesLane({
    super.key,
    required this.sound,
    required this.targetInset,
    required this.child,
  });

  final int sound;

  /// Distancia del centro del círculo al final de la barra.
  final double targetInset;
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
    required this.ringColor,
  })  : elapsed = game.elapsed,
        super(repaint: game.elapsed);

  static const double _maxRadius = 13;

  final FallingNotesProvider game;
  final ValueListenable<Duration> elapsed;
  final int sound;
  final double targetInset;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(_maxRadius, size.height / 2 - 2);
    if (radius <= 0) return;
    final y = size.height / 2;
    final targetX = size.width - targetInset;

    canvas.drawCircle(
      Offset(targetX, y),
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
      final center = Offset(
        radius + (targetX - radius) * math.min(progress, 1),
        y,
      );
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
  }

  @override
  bool shouldRepaint(_LanePainter oldDelegate) =>
      oldDelegate.game != game ||
      oldDelegate.sound != sound ||
      oldDelegate.targetInset != targetInset ||
      oldDelegate.ringColor != ringColor;
}
