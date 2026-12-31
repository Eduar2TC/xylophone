import 'package:flutter/material.dart';

/// Botón de texto de un diálogo. Usa el color de los iconos, que se lee bien
/// sobre el fondo de los diálogos en todos los temas.
class DialogAction extends StatelessWidget {
  const DialogAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).iconTheme.color,
        backgroundColor: Colors.transparent,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
