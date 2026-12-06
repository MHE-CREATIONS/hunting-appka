import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/astro/slunce.dart';

void main() {
  // Referenční hodnoty: NOAA Solar Calculator, Praha 50,0755 N, 14,4378 E.
  const lat = 50.0755;
  const lon = 14.4378;

  void blizko(DateTime? skutecny, DateTime ocekavanyUtc, {int tolerance = 3}) {
    expect(skutecny, isNotNull);
    final rozdil = skutecny!.difference(ocekavanyUtc).inMinutes.abs();
    expect(rozdil, lessThanOrEqualTo(tolerance), reason: 'čekáno $ocekavanyUtc, vyšlo $skutecny');
  }

  test('Praha, letní slunovrat 2026', () {
    final c = vypoctiSlunce(DateTime(2026, 6, 21), lat, lon);
    // Východ 4:52 SELČ, západ 21:13 SELČ.
    blizko(c.vychod, DateTime.utc(2026, 6, 21, 2, 52));
    blizko(c.zapad, DateTime.utc(2026, 6, 21, 19, 13));
  });

  test('Praha, zimní slunovrat 2026', () {
    final c = vypoctiSlunce(DateTime(2026, 12, 21), lat, lon);
    // Východ 7:59 SEČ, západ 16:02 SEČ.
    blizko(c.vychod, DateTime.utc(2026, 12, 21, 6, 59));
    blizko(c.zapad, DateTime.utc(2026, 12, 21, 15, 2));
  });

  test('Občanský soumrak je po západu a svítání před východem', () {
    final c = vypoctiSlunce(DateTime(2026, 11, 28), lat, lon);
    expect(c.obcanskySoumrak!.isAfter(c.zapad!), isTrue);
    expect(c.obcanskyUsvit!.isBefore(c.vychod!), isTrue);
    // V listopadu trvá občanský soumrak v Praze zhruba 35–40 minut.
    final delka = c.obcanskySoumrak!.difference(c.zapad!).inMinutes;
    expect(delka, inInclusiveRange(32, 45));
  });

  test('Za polárním kruhem v zimě slunce nevyjde', () {
    final c = vypoctiSlunce(DateTime(2026, 12, 21), 78.2, 15.6); // Svalbard
    expect(c.vychod, isNull);
    expect(c.zapad, isNull);
  });
}
