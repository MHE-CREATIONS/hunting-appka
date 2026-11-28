import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/astro/mesic.dart';

void main() {
  // Okolí Mělníka. Reference: aplikace Počasí v telefonu (28. 11. 2026):
  // východ měsíce 20:15 SEČ, západ 11:37 SEČ, ubývající měsíc.
  const lat = 50.30;
  const lon = 14.45;

  void blizko(DateTime? skutecny, DateTime ocekavanyUtc, {int tolerance = 6}) {
    expect(skutecny, isNotNull);
    final rozdil = skutecny!.toUtc().difference(ocekavanyUtc).inMinutes.abs();
    expect(rozdil, lessThanOrEqualTo(tolerance), reason: 'čekáno $ocekavanyUtc, vyšlo ${skutecny.toUtc()}');
  }

  test('východ a západ měsíce 28. 11. 2026', () {
    // Test běží v UTC, den 28. 11. v UTC obsahuje oba jevy.
    final c = casyMesice(DateTime(2026, 11, 28), lat, lon);
    blizko(c.vychod, DateTime.utc(2026, 11, 28, 19, 15));
    blizko(c.zapad, DateTime.utc(2026, 11, 28, 10, 37));
  }, testOn: '!browser');

  test('fáze: 28. 11. 2026 ubývající měsíc, osvětlení kolem 80 %', () {
    final o = osvetleniMesice(DateTime.utc(2026, 11, 28, 20));
    expect(o.nazevFaze, FazeMesice.ubyvajici);
    expect(o.dorusta, isFalse);
    expect(o.osvetleno, inInclusiveRange(0.7, 0.9));
  });

  test('úplněk 24. 11. 2026', () {
    final o = osvetleniMesice(DateTime.utc(2026, 11, 24, 15));
    expect(o.osvetleno, greaterThan(0.98));
    expect(o.nazevFaze, FazeMesice.uplnek);
  });

  test('výška slunce v poledne v létě je vysoko, o půlnoci pod obzorem', () {
    expect(vyskaSlunce(DateTime.utc(2026, 6, 21, 11), lat, lon), greaterThan(60));
    expect(vyskaSlunce(DateTime.utc(2026, 6, 21, 23), lat, lon), lessThan(0));
  });
}
