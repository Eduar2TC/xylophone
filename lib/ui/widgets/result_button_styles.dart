import 'package:flutter/material.dart';

/// Botones del resultado, según la jerarquía de Material: uno principal relleno
/// y los demás con menos peso, pero con fondo y borde para que se vea que se
/// pueden pulsar.
abstract final class ResultButtonStyles {
  static const Size _minimumSize = Size(48, 48);
  static const TextStyle _textStyle =
      TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

  /// Los colores de las estrellas: se leen bien en todos los temas.
  static final ButtonStyle primary = FilledButton.styleFrom(
    backgroundColor: const Color(0xffffc107),
    foregroundColor: const Color(0xff1e1c14),
    minimumSize: _minimumSize,
    textStyle: _textStyle,
  );

  static ButtonStyle secondary(BuildContext context) {
    final color = Theme.of(context).iconTheme.color!;
    return FilledButton.styleFrom(
      backgroundColor: color.withValues(alpha: 0.12),
      foregroundColor: color,
      side: BorderSide(color: color.withValues(alpha: 0.5)),
      minimumSize: _minimumSize,
      textStyle: _textStyle,
    );
  }
}
