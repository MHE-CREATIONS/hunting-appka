import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/theme/barvy_stavu.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';

/// Kontrastní poměr podle WCAG 2.1.
double kontrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final motiv in Motiv.values) {
    group(motiv.nazev, () {
      final b = motivPro(motiv).colorScheme;

      test('hlavní text je čitelný na pozadí i na kartách', () {
        expect(kontrast(b.onSurface, b.surface), greaterThanOrEqualTo(motiv == Motiv.nocni ? 4.5 : 7));
        expect(kontrast(b.onSurface, b.surfaceContainer), greaterThanOrEqualTo(4.5));
      });

      test('vedlejší text a akcent jsou dost kontrastní', () {
        expect(kontrast(b.onSurfaceVariant, b.surfaceContainer), greaterThanOrEqualTo(motiv == Motiv.nocni ? 3 : 4.5));
        expect(kontrast(b.primary, b.surface), greaterThanOrEqualTo(4.5));
        expect(kontrast(b.onPrimary, b.primary), greaterThanOrEqualTo(4.5));
      });

      test('značky a termíny dob lovu jsou čitelné na všech podkladech', () {
        final s = motivPro(motiv).extension<BarvyStavu>()!;
        final mez = motiv == Motiv.nocni ? 3 : 4.5;
        for (final podklad in [b.surface, b.surfaceContainer, b.surfaceContainerHighest, s.otevrenyRadek]) {
          for (final barva in [s.vDobe, s.konci, s.mimo, s.neznamy, b.primary, b.onSurface, b.onSurfaceVariant]) {
            expect(kontrast(barva, podklad), greaterThanOrEqualTo(mez), reason: '$barva na $podklad');
          }
        }
        expect(kontrast(s.upozorneniText, s.upozorneniPlocha), greaterThanOrEqualTo(4.5));
      });
    });
  }

  test('noční režim neobsahuje modrou ani zelenou složku v textu', () {
    final b = motivPro(Motiv.nocni).colorScheme;
    for (final c in [b.onSurface, b.onSurfaceVariant, b.primary]) {
      expect(c.r, greaterThan(c.g * 3));
      expect(c.r, greaterThan(c.b * 3));
    }
  });

  test('rohy jsou hranaté, nejvýš 6 px, žádné ovály', () {
    for (final motiv in Motiv.values) {
      final t = motivPro(motiv);
      final tvary = [
        t.cardTheme.shape,
        t.dialogTheme.shape,
        t.bottomSheetTheme.shape,
        t.chipTheme.shape,
        t.navigationBarTheme.indicatorShape,
        t.floatingActionButtonTheme.shape,
        t.filledButtonTheme.style?.shape?.resolve({}),
        t.outlinedButtonTheme.style?.shape?.resolve({}),
        t.textButtonTheme.style?.shape?.resolve({}),
        t.segmentedButtonTheme.style?.shape?.resolve({}),
      ];
      for (final tvar in tvary) {
        final rohy = (tvar! as RoundedRectangleBorder).borderRadius.resolve(TextDirection.ltr);
        expect(rohy.topLeft.x, inInclusiveRange(1, 6));
      }
    }
  });
}
