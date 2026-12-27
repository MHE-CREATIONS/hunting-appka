import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/typy.dart';

/// Co přibylo ve které verzi databáze. Test z toho skládá starší podobu
/// souboru, jakou má telefon s dřívějším vydáním. Při změně schématu sem
/// přidejte řádek.
final _pribylo = <int, List<String>>{
  2: ['ALTER TABLE honitby DROP COLUMN vymera_ha'],
  3: [
    'DROP TABLE vysetreni',
    'DROP TABLE nalozeni',
    'DROP TABLE ulovky',
    'DROP TABLE plomby',
    for (final s in ['nazev', 'adresa', 'psc', 'ic', 'dic', 'telefon', 'email'])
      'ALTER TABLE honitby DROP COLUMN uzivatel_$s',
    'ALTER TABLE honitby DROP COLUMN okres',
  ],
  4: ['ALTER TABLE honitby DROP COLUMN barva', 'DROP TABLE doklady'],
  5: ['ALTER TABLE ulovky DROP COLUMN vekova_trida', 'DROP TABLE plan_lovu'],
  6: ['DROP TABLE kontakty_honiteb'],
  7: ['DROP TABLE teritoria'],
};

void main() {
  late Directory slozka;
  late File soubor;

  setUp(() async {
    slozka = await Directory.systemTemp.createTemp('migrace');
    soubor = File('${slozka.path}/db.sqlite');
  });
  tearDown(() => slozka.delete(recursive: true));

  /// Databáze s jednou honitbou a zařízením (tabulky z verze 1).
  Future<Databaze> sDaty() async {
    final db = Databaze(NativeDatabase(soubor));
    await db.ulozHonitbu(nazev: 'Bukový vrch', kod: 'CZ1', hraniceGeojson: '{}');
    await db.pridejZarizeni(typ: TypZarizeni.posed, nazev: 'Posed 1', lat: 49, lon: 16);
    return db;
  }

  /// Ověří, že se po převodu nic neztratilo a jde zapisovat do všech tabulek.
  Future<void> zkontroluj() async {
    final db = Databaze(NativeDatabase(soubor));
    addTearDown(db.close);
    final h = (await db.sledujHonitby().first).single;
    expect(h.nazev, 'Bukový vrch');
    expect((await db.sledujZarizeni().first).single.nazev, 'Posed 1');
    expect((await db.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), db.schemaVersion);
    // Každý sloupec, který aplikace zná, v souboru opravdu je.
    for (final t in db.allTables) {
      final sloupce = await db.customSelect('PRAGMA table_info(${t.actualTableName})').get();
      expect(
        sloupce.map((r) => r.read<String>('name')),
        containsAll(t.$columns.map((c) => c.name)),
        reason: 'tabulka ${t.actualTableName}',
      );
    }
    await db.ulozPlanDruhu(honitbaId: h.id, sezona: 2026, druh: 'Muflon', kusy: {'samec1': 2});
    expect(await db.pouzitePrilohy(), isEmpty);
  }

  for (final verze in [1, 2, 3, 4, 5, 6]) {
    test('převod databáze z verze $verze zachová data', () async {
      final db = await sDaty();
      await db.customStatement('PRAGMA foreign_keys = OFF');
      for (var v = db.schemaVersion; v > verze; v--) {
        for (final krok in _pribylo[v]!) {
          await db.customStatement(krok);
        }
      }
      await db.customStatement('PRAGMA user_version = $verze');
      await db.close();
      await zkontroluj();
    });

    test('návrat ze staršího sestavení (verze $verze) databázi nerozbije', () async {
      // Starší sestavení jen přepíše číslo verze, nové sloupce v souboru zůstanou.
      final db = await sDaty();
      await db.customStatement('PRAGMA user_version = $verze');
      await db.close();
      await zkontroluj();
    });
  }
}
