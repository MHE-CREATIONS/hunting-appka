import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/nli/nli_klient.dart';
import 'package:lovecka_appka/data/typy.dart';

void main() {
  late Databaze db;

  setUp(() => db = Databaze(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('uloží zařízení a vrátí ho v seznamu, nejnovější první', () async {
    await db.pridejZarizeni(typ: TypZarizeni.posed, nazev: 'Posed u lesa', lat: 49.1, lon: 16.2);
    await Future<void>.delayed(const Duration(milliseconds: 1100)); // časy se ukládají po sekundách
    await db.pridejZarizeni(typ: TypZarizeni.vnadiste, nazev: 'Vnadiště 1', lat: 49.2, lon: 16.3, poznamka: 'kukuřice');

    final seznam = await db.sledujZarizeni().first;
    expect(seznam.map((z) => z.nazev), ['Vnadiště 1', 'Posed u lesa']);
    expect(seznam.first.typ, TypZarizeni.vnadiste);
    expect(seznam.first.poznamka, 'kukuřice');
  });

  test('obrys z mapy nepřepíše celou uloženou hranici, neúplnou ano', () async {
    DetailHonitby honitba(double velikost, {required bool zMapy}) => DetailHonitby(
      kod: 'CZ1',
      nazev: 'Zkušební',
      zMapy: zMapy,
      tvar: Polygon([
        [
          (lat: 49.0, lon: 16.0),
          (lat: 49.0, lon: 16 + velikost),
          (lat: 49.05, lon: 16 + velikost),
          (lat: 49.05, lon: 16.0),
        ],
      ]),
    );
    Future<String?> hranice() async => (await db.sledujHonitby().first).single.hraniceGeojson;

    final cast = honitba(0.02, zMapy: true);
    final presna = honitba(0.05, zMapy: false);
    await db.ulozHonitbuZNli(cast);
    await db.ulozHonitbuZNli(presna);
    expect(await hranice(), presna.tvar.toGeojson());
    await db.ulozHonitbuZNli(honitba(0.0501, zMapy: true));
    expect(await hranice(), presna.tvar.toGeojson());

    await db.ulozHonitbuZNli(honitba(0.02, zMapy: false));
    final cela = honitba(0.05, zMapy: true);
    await db.ulozHonitbuZNli(cela);
    expect(await hranice(), cela.tvar.toGeojson());
  });

  test('počítá zařízení podle typu (pro výchozí název)', () async {
    await db.pridejZarizeni(typ: TypZarizeni.posed, nazev: 'Posed 1', lat: 49, lon: 16);
    await db.pridejZarizeni(typ: TypZarizeni.posed, nazev: 'Posed 2', lat: 49, lon: 16);
    await db.pridejZarizeni(typ: TypZarizeni.krmelec, nazev: 'Krmelec 1', lat: 49, lon: 16);

    expect(await db.pocetZarizeni(TypZarizeni.posed), 2);
    expect(await db.pocetZarizeni(TypZarizeni.fotopast), 0);
  });

  test('smazání zařízení smaže i jeho doplnění', () async {
    final id = await db.pridejZarizeni(typ: TypZarizeni.vnadiste, nazev: 'V1', lat: 49, lon: 16);
    await db
        .into(db.doplneniTabulka)
        .insert(
          DoplneniTabulkaCompanion.insert(
            zarizeniId: id,
            datum: DateTime(2026, 11, 28),
            material: 'kukuřice',
            mnozstvi: 25,
          ),
        );
    await db.smazZarizeni(id);
    expect(await db.select(db.doplneniTabulka).get(), isEmpty);
  });
}
