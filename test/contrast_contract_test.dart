import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:desktop_novadh_app/theme/one_dark_pro.dart';

/// P2 — AA 4.5:1 para texto y 3:1 para límites e iconos (WCAG 1.4.11).
///
/// Las medidas se toman del [ThemeData] real y de los helpers del tema, no
/// de copias de la paleta: si el tema cambia, el test falla.
double _linearize(double channel) {
  return channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _luminance(Color color) {
  return 0.2126 * _linearize(color.r) +
      0.7152 * _linearize(color.g) +
      0.0722 * _linearize(color.b);
}

double _contrast(Color foreground, Color background) {
  final a = _luminance(foreground);
  final b = _luminance(background);
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

void main() {
  final theme = buildNovadhTheme();

  test('P2 · texto ≥ 4.5:1 sobre sus fondos', () {
    final combos = <String, (Color, Color)>{
      'body / background': (
        theme.textTheme.bodyMedium!.color!,
        OneDarkPro.background,
      ),
      'bodySmall / card': (
        theme.textTheme.bodySmall!.color!,
        OneDarkPro.card,
      ),
      'titleLarge / background': (
        theme.textTheme.titleLarge!.color!,
        OneDarkPro.background,
      ),
      'blueText / sidebar': (OneDarkPro.blueText, OneDarkPro.sidebar),
      'blueText / darker': (OneDarkPro.blueText, OneDarkPro.darker),
      'darker / buttonBlue': (OneDarkPro.darker, OneDarkPro.buttonBlue),
      'fg / cardHover': (OneDarkPro.fg, OneDarkPro.cardHover),
      'yellowText / darker': (OneDarkPro.yellowText, OneDarkPro.darker),
      'yellowText / card': (OneDarkPro.yellowText, OneDarkPro.card),
    };

    for (final entry in combos.entries) {
      final (foreground, background) = entry.value;
      final ratio = _contrast(foreground, background);
      expect(
        ratio,
        greaterThanOrEqualTo(4.5),
        reason: '${entry.key}: ${ratio.toStringAsFixed(2)}:1',
      );
    }
  });

  test('N1 · TextTheme solo usa 12/14/20', () {
    final styles = buildNovadhTheme().textTheme;
    final sizes = <String, double?>{
      'displayLarge': styles.displayLarge?.fontSize,
      'displayMedium': styles.displayMedium?.fontSize,
      'displaySmall': styles.displaySmall?.fontSize,
      'headlineLarge': styles.headlineLarge?.fontSize,
      'headlineMedium': styles.headlineMedium?.fontSize,
      'headlineSmall': styles.headlineSmall?.fontSize,
      'titleLarge': styles.titleLarge?.fontSize,
      'titleMedium': styles.titleMedium?.fontSize,
      'titleSmall': styles.titleSmall?.fontSize,
      'bodyLarge': styles.bodyLarge?.fontSize,
      'bodyMedium': styles.bodyMedium?.fontSize,
      'bodySmall': styles.bodySmall?.fontSize,
      'labelLarge': styles.labelLarge?.fontSize,
      'labelMedium': styles.labelMedium?.fontSize,
      'labelSmall': styles.labelSmall?.fontSize,
    };

    for (final entry in sizes.entries) {
      if (entry.value == null) continue;
      expect(
        entry.value,
        anyOf(<double>[12, 14, 20]),
        reason: '${entry.key}: ${entry.value}px fuera de la escala',
      );
    }
  });

  test('P2 · acentos *Text ≥ 6:1 sobre background/sidebar/darker', () {
    final accents = <String, Color>{
      'blueText': OneDarkPro.blueText,
      'redText': OneDarkPro.redText,
      'greenText': OneDarkPro.greenText,
      'yellowText': OneDarkPro.yellowText,
    };
    final backgrounds = <String, Color>{
      'background': OneDarkPro.background,
      'sidebar': OneDarkPro.sidebar,
      'darker': OneDarkPro.darker,
    };

    for (final accent in accents.entries) {
      for (final background in backgrounds.entries) {
        final ratio = _contrast(accent.value, background.value);
        expect(
          ratio,
          greaterThanOrEqualTo(6.0),
          reason: '${accent.key} / ${background.key}: '
              '${ratio.toStringAsFixed(2)}:1',
        );
      }
    }
  });

  test('P2 · fgMid sobre cardHover no se usa como texto', () {
    // Documenta por qué el hover de fila usa `card` y el subtítulo del
    // sidebar sube a `fg`: 4.49:1 no alcanza AA.
    final ratio = _contrast(OneDarkPro.fgMid, OneDarkPro.cardHover);
    expect(ratio, lessThan(4.5), reason: '${ratio.toStringAsFixed(2)}:1');
  });

  test('P2 · límites e iconos ≥ 3:1', () {
    final thumb = theme.scrollbarTheme.thumbColor!.resolve(<WidgetState>{})!;
    final ring = focusRing()
        .resolve(<WidgetState>{WidgetState.focused})!
        .color;
    final primaryRing = focusRing(color: OneDarkPro.darker)
        .resolve(<WidgetState>{WidgetState.focused})!
        .color;

    final combos = <String, (Color, Color)>{
      'scrollbar / sidebar': (thumb, OneDarkPro.sidebar),
      'scrollbar / card': (thumb, OneDarkPro.card),
      'scrollbar / darker': (thumb, OneDarkPro.darker),
      'scrollbar / cardHover': (thumb, OneDarkPro.cardHover),
      'focus ring / sidebar': (ring, OneDarkPro.sidebar),
      'focus ring / cardHover': (ring, OneDarkPro.cardHover),
      'primary ring / buttonBlue': (primaryRing, OneDarkPro.buttonBlue),
    };

    for (final entry in combos.entries) {
      final (foreground, background) = entry.value;
      final ratio = _contrast(foreground, background);
      expect(
        ratio,
        greaterThanOrEqualTo(3.0),
        reason: '${entry.key}: ${ratio.toStringAsFixed(2)}:1',
      );
    }
  });
}
