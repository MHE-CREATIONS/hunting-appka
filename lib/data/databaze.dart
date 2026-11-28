import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'typy.dart';

part 'databaze.g.dart';

/// Lokální databáze v telefonu (SQLite přes knihovnu Drift).
///
/// Vše se ukládá hned do telefonu a funguje bez signálu. Synchronizace se
/// serverem přijde v pozdější etapě, proto má každý záznam čas vytvoření
/// a změny.
///
/// Po změně tabulek je potřeba:
///  1. zvýšit [schemaVersion] a doplnit migraci v [migration],
///  2. spustit `dart run build_runner build`.

mixin _Casy on Table {
  DateTimeColumn get vytvoreno => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get zmeneno => dateTime().withDefault(currentDateAndTime)();
}

/// Honitba je střed datového modelu, všechno ostatní k ní patří.
@DataClassName('Honitba')
class Honitby extends Table with _Casy {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nazev => text().withLength(min: 1, max: 120)();

  /// Kód honitby podle NLI (Národní lesnický institut).
  TextColumn get kod => text().nullable()();
  TextColumn get typ => textEnum<TypHonitby>().withDefault(Constant(TypHonitby.honitba.name))();

  /// Hranice jako GeoJSON (Polygon, WGS 84).
  TextColumn get hraniceGeojson => text().nullable()();

  /// Výměra v hektarech podle NLI (od verze schématu 2).
  RealColumn get vymeraHa => real().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Vlastní části honitby: úseky, leče, klidové zóny a podobně.
@DataClassName('Zona')
class Zony extends Table with _Casy {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get honitbaId => integer().references(Honitby, #id, onDelete: KeyAction.cascade)();
  TextColumn get nazev => text().withLength(min: 1, max: 120)();
  TextColumn get typ => textEnum<TypZony>()();
  TextColumn get polygonGeojson => text()();

  /// Barva jako ARGB číslo.
  IntColumn get barva => integer().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Myslivecká zařízení a další body zájmu (POI).
@DataClassName('Zarizeni')
class ZarizeniTabulka extends Table with _Casy {
  @override
  String get tableName => 'zarizeni';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get honitbaId => integer().nullable().references(Honitby, #id, onDelete: KeyAction.setNull)();
  TextColumn get typ => textEnum<TypZarizeni>()();
  TextColumn get nazev => text().withLength(min: 1, max: 120)();
  RealColumn get lat => real()();
  RealColumn get lon => real()();
  TextColumn get stav => text().nullable()();
  TextColumn get poznamka => text().nullable()();

  /// Odhad denní spotřeby pro plánovač doplňování (např. 2 kg za den).
  RealColumn get denniSpotreba => real().nullable()();
  TextColumn get jednotka => text().nullable()();
}

/// Záznam o doplnění zařízení (vnadiště, krmelec, slanisko…).
@DataClassName('Doplneni')
class DoplneniTabulka extends Table with _Casy {
  @override
  String get tableName => 'doplneni';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get zarizeniId => integer().references(ZarizeniTabulka, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get datum => dateTime()();
  TextColumn get material => text()();
  RealColumn get mnozstvi => real()();
  TextColumn get jednotka => text().withDefault(const Constant('kg'))();

  /// Kolik zbývalo při kontrole, z toho se upřesní spotřeba.
  RealColumn get zbytek => real().nullable()();
  TextColumn get poznamka => text().nullable()();
}

@DriftDatabase(tables: [Honitby, Zony, ZarizeniTabulka, DoplneniTabulka])
class Databaze extends _$Databaze {
  Databaze([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'lovecka_appka'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, z, na) async {
      if (z < 2) await m.addColumn(honitby, honitby.vymeraHa);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // Zařízení a POI

  Stream<List<Zarizeni>> sledujZarizeni() =>
      (select(zarizeniTabulka)..orderBy([(t) => OrderingTerm.desc(t.vytvoreno)])).watch();

  Future<int> pridejZarizeni({
    required TypZarizeni typ,
    required String nazev,
    required double lat,
    required double lon,
    String? poznamka,
  }) => into(zarizeniTabulka)
      .insert(ZarizeniTabulkaCompanion.insert(typ: typ, nazev: nazev, lat: lat, lon: lon, poznamka: Value(poznamka)));

  Future<void> smazZarizeni(int id) => (delete(zarizeniTabulka)..where((t) => t.id.equals(id))).go();

  /// Kolik zařízení daného typu už existuje (pro výchozí název „Posed 3“).
  Future<int> pocetZarizeni(TypZarizeni typ) async {
    final pocet = zarizeniTabulka.id.count();
    final dotaz = selectOnly(zarizeniTabulka)
      ..addColumns([pocet])
      ..where(zarizeniTabulka.typ.equalsValue(typ));
    return (await dotaz.getSingle()).read(pocet) ?? 0;
  }

  // Honitby

  Stream<List<Honitba>> sledujHonitby() => (select(honitby)..orderBy([(t) => OrderingTerm.asc(t.nazev)])).watch();

  /// Uloží honitbu z NLI. Když už honitba se stejným kódem existuje, přepíše
  /// její hranice (např. po změně zakreslení).
  Future<int> ulozHonitbu({
    required String nazev,
    required String kod,
    required String hraniceGeojson,
    double? vymeraHa,
  }) async {
    final existujici = await (select(honitby)..where((t) => t.kod.equals(kod))).getSingleOrNull();
    if (existujici != null) {
      await (update(honitby)..where((t) => t.id.equals(existujici.id))).write(
        HonitbyCompanion(
          nazev: Value(nazev),
          hraniceGeojson: Value(hraniceGeojson),
          vymeraHa: Value(vymeraHa),
          zmeneno: Value(DateTime.now()),
        ),
      );
      return existujici.id;
    }
    return into(honitby).insert(
      HonitbyCompanion.insert(
        nazev: nazev,
        kod: Value(kod),
        hraniceGeojson: Value(hraniceGeojson),
        vymeraHa: Value(vymeraHa),
      ),
    );
  }

  Future<void> smazHonitbu(int id) => (delete(honitby)..where((t) => t.id.equals(id))).go();
}
