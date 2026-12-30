import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xylophone/providers/lesson_provider.dart';

/// Ilumina la nota que toca en "Seguir la luz" y atenúa las demás.
class LessonHighlight extends StatelessWidget {
  const LessonHighlight({super.key, required this.sound, required this.child});

  static const double dimmedOpacity = 0.35;
  static const Color _glowColor = Color(0xffffc107);

  final int sound;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final hasTarget =
        context.select<LessonProvider, bool>((l) => l.targetSound != null);
    final step = context.select<LessonProvider, int?>(
      (l) => l.targetSound == sound ? l.step : null,
    );
    final borderColor = Theme.of(context).iconTheme.color ?? Colors.white;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: hasTarget && step == null ? dimmedOpacity : 1,
          child: child,
        ),
        if (step != null)
          Positioned.fill(
            child: IgnorePointer(
              // La clave repite el destello si la misma nota toca dos veces.
              child: TweenAnimationBuilder<double>(
                key: ValueKey(step),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOut,
                tween: Tween(begin: 0, end: 1),
                builder: (_, value, _) => DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: borderColor,
                      width: lerpDouble(9, 4, value)!,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _glowColor,
                        blurRadius: lerpDouble(32, 14, value)!,
                        blurStyle: BlurStyle.outer,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
