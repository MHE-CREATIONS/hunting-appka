import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/meteo/meteo.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/data/udrzba.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'meteo_test.dart' show odpoved;

void main() {
  late Directory slozka;
  late File souborDb;
  late Databaze db;
  late SharedPreferences nastaveni;
  late Udrzba udrzba;
  final ted = DateTime.now();

  setUp(() async {
    slozka = await Directory.systemTemp.createTemp('udrzba');
    souborDb = File('${slozka.path}/db.sqlite');
    db = Databaze(NativeDatabase(souborDb));
    SharedPreferences.setMockInitialValues({});
    nastaveni = await SharedPreferences.getInstance();
    udrzba = Udrzba(db: db, nastaveni: nastaveni, mista: () => {'buk'}, dokumenty: () async => slozka);
  });
  tearDown(() async {
    await db.close();
    await slozka.delete(recursive: true);
  });

  Future<File> priloha(String cesta, {int stariDni = 10}) async {
    final f = await File('${slozka.path}/$cesta').create(recursive: true);
    await f.setLastModified(ted.subtract(Duration(days: stariDni)));
    return f;
  }

  test('smaže jen staré přílohy, na které nic neodkazuje', () async {
    final doklad = await priloha('doklady/doklad_1_listek.pdf');
    final prodej = await priloha('doklady/doklad_2_prodej.pdf');
    final protokol = await priloha('protokoly/protokol_3_svu.pdf');
    final osirely = await priloha('doklady/doklad_4_stary.pdf');
    final rozepsany = await priloha('doklady/doklad_5_novy.pdf', stariDni: 0);
    final objednavka = await priloha('objednavky/objednavka.pdf');

    await db.ulozDoklad(DokladyCompanion.insert(typ: TypDokladu.loveckyListek, soubor: Value(doklad.path)));
    final u = await db.ulozUlovek(UlovkyCompanion.insert(datum: ted, druh: 'Prase divoké'));
    // Cesta z doby před aktualizací na iPhonu: jiná složka, stejný soubor.
    await db.ulozNalozeni(
      NalozeniTabulkaCompanion.insert(
        ulovekId: u,
        typ: TypNalozeni.vykup,
        datum: ted,
        doklad: const Value('/jina/slozka/doklady/doklad_2_prodej.pdf'),
      ),
    );
    await db.ulozVysetreni(
      VysetreniTabulkaCompanion.insert(ulovekId: u, odebrano: ted, protokolSoubor: Value(protokol.path)),
    );

    expect(await udrzba.uklidPrilohy(ted), 2);
    expect([doklad, prodej, protokol, rozepsany].every((f) => f.existsSync()), isTrue);
    expect(osirely.existsSync() || objednavka.existsSync(), isFalse);
  });

  test('když databázi nejde přečíst, nesmaže nic', () async {
    final f = await priloha('doklady/doklad_1_listek.pdf');
    await db.customStatement('DROP TABLE doklady');
    await udrzba.spustJednouDenne(ted: ted);
    expect(f.existsSync(), isTrue);
  });

  test('smaže počasí smazaných míst a prošlé předpovědi', () async {
    Future<void> uloz(String? misto, DateTime cas) =>
        MeteoMezipamet(nastaveni, misto: misto).uloz(odpoved(cas.toUtc()), cas);
    await uloz(null, ted.subtract(const Duration(days: 5)));
    await uloz('buk', ted);
    await uloz('smazane', ted);
    await nastaveni.setString('meteo_mista', jsonEncode([]));
    await udrzba.uklidPocasi(ted);
    expect(nastaveni.getKeys(), {'meteo_posledni_buk', 'meteo_mista'});
  });

  test('po smazání velkých dat se soubor databáze zmenší', () async {
    final id = await db.ulozHonitbu(nazev: 'H', kod: 'CZ1', hraniceGeojson: 'x' * 2000000);
    expect(await db.zmensiSoubor(), isFalse);
    await db.smazHonitbu(id);
    final pred = souborDb.lengthSync();
    expect(await db.zmensiSoubor(), isTrue);
    expect(souborDb.lengthSync(), lessThan(pred ~/ 5));
  });

  test('běží nejvýš jednou denně', () async {
    await udrzba.spustJednouDenne(ted: ted);
    final f = await priloha('doklady/doklad_1_x.pdf');
    await udrzba.spustJednouDenne(ted: ted.add(const Duration(hours: 5)));
    expect(f.existsSync(), isTrue);
    await udrzba.spustJednouDenne(ted: ted.add(const Duration(days: 1, minutes: 1)));
    expect(f.existsSync(), isFalse);
  });
}
