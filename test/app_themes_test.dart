import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xylophone/core/constants/app_themes.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  final themes = {
    'charcoal': AppThemes.charcoal,
    'ocean': AppThemes.ocean,
    'light': AppThemes.light,
    'dark': AppThemes.dark,
  };

  // 3:1 es el contraste mínimo de WCAG para los controles.
  themes.forEach((name, theme) {
    test('los switches se distinguen del fondo en $name', () {
      final background = theme.scaffoldBackgroundColor;
      final colors = theme.switchTheme;
      for (final states in [<WidgetState>{}, {WidgetState.selected}]) {
        final thumb = colors.thumbColor!.resolve(states)!;
        final track = colors.trackColor!.resolve(states)!;
        final outline = colors.trackOutlineColor!.resolve(states)!;
        expect(contrast(outline, background), greaterThanOrEqualTo(3));
        expect(contrast(thumb, track), greaterThanOrEqualTo(3));
      }
    });
  });

  test('cada tema tiene su propio color de encendido', () {
    final active = themes.values
        .map((t) => t.switchTheme.trackColor!.resolve({WidgetState.selected}));
    expect(active.toSet(), hasLength(themes.length));
  });
}
