import 'package:flutter/material.dart';

class AppThemes {
  /// Colores de los switches de un tema. Apagado, el borde usa el color del
  /// botón para que el switch no se confunda con el fondo.
  static SwitchThemeData _switchTheme({
    required Color activeTrack,
    required Color activeThumb,
    required Color inactiveTrack,
    required Color inactiveThumb,
  }) {
    WidgetStateProperty<Color> byState(Color active, Color inactive) =>
        WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? active : inactive,
        );
    return SwitchThemeData(
      thumbColor: byState(activeThumb, inactiveThumb),
      trackColor: byState(activeTrack, inactiveTrack),
      trackOutlineColor: byState(activeTrack, inactiveThumb),
    );
  }

  static final ThemeData charcoal = ThemeData(
    brightness: Brightness.dark,
    switchTheme: _switchTheme(
      activeTrack: const Color(0xff7473d4),
      activeThumb: const Color(0xffffffff),
      inactiveTrack: const Color(0xff34353d),
      inactiveThumb: const Color(0xff8f8c93),
    ),
    primaryColor: const Color(0xFF23242a),
    scaffoldBackgroundColor: const Color(0xFF23242a),
    colorScheme: ColorScheme.fromSwatch().copyWith(
      secondary: const Color(0xFF0F0F0F),
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F0F0F),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      titleLarge: TextStyle(color: Colors.white),
      headlineSmall: TextStyle(color: Colors.white),
    ),
    iconTheme: const IconThemeData(color: Colors.white),
    dividerColor: Colors.white24,
    // Botón circular y otros colores personalizados
    buttonTheme: const ButtonThemeData(
      buttonColor: Color(0xff8f8c93),
      textTheme: ButtonTextTheme.primary,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Color(0xFF282828),
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      contentTextStyle: TextStyle(color: Colors.white70, fontSize: 16),
    ),
    // Puedes agregar más propiedades si usas ElevatedButton, TextButton, etc.
  );
  static final ThemeData ocean = ThemeData(
    brightness: Brightness.dark,
    switchTheme: _switchTheme(
      activeTrack: const Color(0xff82ccdd),
      activeThumb: const Color(0xff0a3d62),
      inactiveTrack: const Color(0xff0a3d62),
      inactiveThumb: const Color(0xff8fb3cc),
    ),
    primaryColor: const Color(0xff0a3d62),
    scaffoldBackgroundColor: const Color(0xff0a3d62),
    colorScheme: ColorScheme.fromSwatch().copyWith(
      secondary: const Color(0xff3c6382),
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xff0a3d62),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      titleLarge: TextStyle(color: Colors.white),
      headlineSmall: TextStyle(color: Colors.white),
    ),
    iconTheme: const IconThemeData(color: Colors.white),
    dividerColor: Colors.white24,
    dialogTheme: const DialogThemeData(
      backgroundColor: Color(0xff3c6382),
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      contentTextStyle: TextStyle(color: Colors.white70, fontSize: 16),
    ),
  );
  static final ThemeData light = ThemeData(
    brightness: Brightness.light,
    switchTheme: _switchTheme(
      activeTrack: const Color(0xff2196f3),
      activeThumb: const Color(0xffffffff),
      inactiveTrack: const Color(0xffeeeeee),
      inactiveThumb: const Color(0xff757575),
    ),
    primaryColor: Colors.white,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSwatch().copyWith(
      secondary: Colors.grey[200],
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black),
      bodyMedium: TextStyle(color: Colors.black87),
      titleLarge: TextStyle(color: Colors.black),
    ),
    iconTheme: const IconThemeData(color: Colors.black),
    dividerColor: Colors.black12,
  );
  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    switchTheme: _switchTheme(
      activeTrack: const Color(0xffe0e0e0),
      activeThumb: const Color(0xff1a1a1a),
      inactiveTrack: const Color(0xff2a2a2a),
      inactiveThumb: const Color(0xff8f8c93),
    ),
    primaryColor: const Color(0xFF1a1a1a),
    scaffoldBackgroundColor: const Color(0xFF1a1a1a),
    colorScheme: const ColorScheme.dark(
      brightness: Brightness.dark,
      primary: Color(0xFF1a1a1a),
      surface: Color(0xFF2a2a2a),
      surfaceContainer: Color(0xFF2a2a2a),
      secondary: Color(0xFF2a2a2a),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F0F0F),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    iconTheme: const IconThemeData(color: Colors.white),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      displayLarge: TextStyle(color: Colors.white),
      displayMedium: TextStyle(color: Colors.white),
      displaySmall: TextStyle(color: Colors.white),
      headlineLarge: TextStyle(color: Colors.white),
      headlineMedium: TextStyle(color: Colors.white),
      headlineSmall: TextStyle(color: Colors.white),
      titleLarge: TextStyle(color: Colors.white),
      titleMedium: TextStyle(color: Colors.white),
      titleSmall: TextStyle(color: Colors.white),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xff8f8c93),
        backgroundColor: const Color(0xFF2a2a2a),
      ),
    ),
  );
}