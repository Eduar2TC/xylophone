import 'package:flutter/material.dart';

class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.iconData,
    required this.tooltip,
    required this.onPress,
  });

  static const Color _background = Color(0xff8f8c93);
  static const Color _icon = Color(0xFF0F0F0F);

  final IconData iconData;
  final String tooltip;

  /// null desactiva y atenúa el botón.
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: TextButton(
        onPressed: onPress,
        style: TextButton.styleFrom(
          shape: const CircleBorder(),
          iconColor: _icon,
          disabledIconColor: _icon.withValues(alpha: 0.4),
          backgroundColor: _background,
          disabledBackgroundColor: _background.withValues(alpha: 0.3),
          foregroundColor: const Color.fromARGB(255, 63, 4, 227),
          animationDuration: const Duration(milliseconds: 100),
          padding: EdgeInsets.zero,
          elevation: 100,
          minimumSize: const Size(35, 35),
          maximumSize: const Size(50, 50),
        ),
        child: Icon(size: 30, iconData),
      ),
    );
  }
}
