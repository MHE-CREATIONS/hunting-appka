import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/doby_lovu.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/features/doklady/doklady_screen.dart';
import 'package:lovecka_appka/features/zarizeni/doplneni.dart';

final _z = Zarizeni(
  id: 1,
  typ: TypZarizeni.vnadiste,
  nazev: 'Vnadiště 1',
  lat: 49,
  lon: 15,
  vytvoreno: DateTime(2026),
  zmeneno: DateTime(2026),
);

Doplneni _d(int den, double kolik, {double? zbytek}) => Doplneni(
  id: den,
  zarizeniId: 1,
  datum: DateTime(2026, 12, den),
  material: 'Kukuřice',
  mnozstvi: kolik,
  jednotka: 'kg',
  zbytek: zbytek,
  vytvoreno: DateTime(2026),
  zmeneno: DateTime(2026),
);

Doklad _doklad(DateTime? konec) =>
    Doklad(id: 1, typ: TypDokladu.pojisteni, platnostDo: konec, vytvoreno: DateTime(2026), zmeneno: DateTime(2026));

void main() {
  test('odhad doplnění z historie', () {
    // 1. 12. doplněno 20 kg, 6. 12. zbývalo 10 kg → 2 kg/den.
    final o = odhadDoplneni(_z, [_d(1, 20), _d(6, 20, zbytek: 10)]);
    expect(o.spotrebaZaDen, closeTo(2, 0.001));
    expect(o.zOdhadu, isTrue);
    // Po 6. 12. je v zařízení 30 kg → vydrží 15 dní.
    expect(o.pristi, DateTime(2026, 12, 21));
  });

  test('bez historie se použije ručně zadaná spotřeba', () {
    final z = _z.copyWith(denniSpotreba: const Value(4));
    final o = odhadDoplneni(z, [_d(1, 20)]);
    expect(o.zOdhadu, isFalse);
    expect(o.pristi, DateTime(2026, 12, 6));
  });

  test('stav dokladu podle konce platnosti', () {
    final ted = DateTime(2026, 12, 18);
    expect(stavDokladu(_doklad(null), ted), StavDokladu.bezOmezeni);
    expect(stavDokladu(_doklad(DateTime(2026, 12, 17)), ted), StavDokladu.neplatny);
    expect(stavDokladu(_doklad(DateTime(2027, 1, 10)), ted), StavDokladu.brzyKonci);
    expect(stavDokladu(_doklad(DateTime(2027, 6, 1)), ted), StavDokladu.platny);
  });

  test('kategorie dob lovu podle pohlaví a věku', () {
    final srnec = dobyLovu.where((p) => p.druh == 'Srnec obecný').map((p) => p.kategorieLovu).toList();
    expect(srnec, containsAll([KategorieLovu.samec, KategorieLovu.samice, KategorieLovu.mlade]));
    expect(dobyLovu.firstWhere((p) => p.druh == 'Prase divoké').kategorieLovu, KategorieLovu.vse);
  });
}
