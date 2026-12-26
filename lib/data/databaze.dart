import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'nli/nli_klient.dart';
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

  // Uživatel honitby, objednavatel vyšetření na SVÚ (od verze schématu 3).
  TextColumn get uzivatelNazev => text().nullable()();
  TextColumn get uzivatelAdresa => text().nullable()();
  TextColumn get uzivatelPsc => text().nullable()();
  TextColumn get uzivatelIc => text().nullable()();
  TextColumn get uzivatelDic => text().nullable()();
  TextColumn get uzivatelTelefon => text().nullable()();
  TextColumn get uzivatelEmail => text().nullable()();
  TextColumn get okres => text().nullable()();

  /// Barva hranice na mapě jako ARGB číslo (od verze schématu 4).
  IntColumn get barva => integer().nullable()();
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

/// Plomby vydané orgánem státní správy myslivosti (§ 49 odst. 1 zákona o myslivosti).
@DataClassName('Plomba')
class Plomby extends Table with _Casy {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get serie => text().nullable()();
  TextColumn get cislo => text()();
  IntColumn get rok => integer()();

  /// Pro jaký druh plomba je (když je to na plombě nebo ve výdejce uvedeno).
  TextColumn get druh => text().nullable()();
  TextColumn get stav => textEnum<StavPlomby>().withDefault(Constant(StavPlomby.volna.name))();
  TextColumn get poznamka => text().nullable()();
}

/// Ulovený, dohledaný nebo nalezený kus.
@DataClassName('Ulovek')
class Ulovky extends Table with _Casy {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get honitbaId => integer().nullable().references(Honitby, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get datum => dateTime()();
  TextColumn get druh => text()();
  TextColumn get kategorie => text().nullable()();
  TextColumn get pohlavi => textEnum<Pohlavi>().withDefault(Constant(Pohlavi.neurceno.name))();

  /// Věková třída samce spárkaté zvěře, 1 až 3 (od verze schématu 5).
  IntColumn get vekovaTrida => integer().nullable()();
  TextColumn get zpusob => textEnum<ZpusobUlovku>().withDefault(Constant(ZpusobUlovku.individualni.name))();

  /// Hmotnost vyvrženého kusu v kg.
  RealColumn get hmotnostKg => real().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();
  IntColumn get plombaId => integer().nullable().references(Plomby, #id, onDelete: KeyAction.setNull)();
  TextColumn get lovec => text().nullable()();
  TextColumn get cisloPovolenky => text().nullable()();

  // Prohlídka proškolenou osobou (zákon 166/1999 Sb. ve znění od 1. 4. 2025).
  DateTimeColumn get prohlidkaDatum => dateTime().nullable()();
  TextColumn get proskolenaOsoba => text().nullable()();
  TextColumn get proskolenaOsobaCislo => text().nullable()();
  BoolColumn get riziko => boolean().withDefault(const Constant(false))();
  TextColumn get poznamka => text().nullable()();
}

/// Vyšetření na svalovce (trichinely) a uložený protokol.
@DataClassName('Vysetreni')
class VysetreniTabulka extends Table with _Casy {
  @override
  String get tableName => 'vysetreni';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get ulovekId => integer().references(Ulovky, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get odebrano => dateTime()();
  TextColumn get metoda =>
      textEnum<MetodaVysetreni>().withDefault(Constant(MetodaVysetreni.traviciAkreditovana.name))();
  TextColumn get laborator => text().nullable()();
  TextColumn get cisloProtokolu => text().nullable()();
  BoolColumn get pirko => boolean().withDefault(const Constant(true))();
  TextColumn get vysledek => textEnum<VysledekVysetreni>().withDefault(Constant(VysledekVysetreni.ceka.name))();
  DateTimeColumn get datumVysledku => dateTime().nullable()();

  /// Cesta k souboru protokolu (PDF nebo fotka) v úložišti aplikace.
  TextColumn get protokolSoubor => text().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Naložení s kusem: vlastní spotřeba, prodej v kůži, výkup, likvidace.
/// Jeden kus může mít víc záznamů (např. prodej více spotřebitelům).
@DataClassName('Nalozeni')
class NalozeniTabulka extends Table with _Casy {
  @override
  String get tableName => 'nalozeni';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get ulovekId => integer().references(Ulovky, #id, onDelete: KeyAction.cascade)();
  TextColumn get typ => textEnum<TypNalozeni>()();
  TextColumn get odberatelTyp => textEnum<OdberatelVKuzi>().nullable()();
  DateTimeColumn get datum => dateTime()();

  /// Jméno nebo firma odběratele, u likvidace asanační podnik.
  TextColumn get odberatel => text().nullable()();
  TextColumn get odberatelAdresa => text().nullable()();
  RealColumn get mnozstviKg => real().nullable()();
  RealColumn get cenaKc => real().nullable()();
  TextColumn get doklad => text().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Doklady a termíny: lovecký lístek, povolenka, pojištění, zbrojní průkaz…
@DataClassName('Doklad')
class Doklady extends Table with _Casy {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get typ => textEnum<TypDokladu>()();

  /// Vlastní název (u typu Jiný doklad, nebo upřesnění).
  TextColumn get nazev => text().nullable()();
  TextColumn get cislo => text().nullable()();
  TextColumn get vydal => text().nullable()();
  DateTimeColumn get platnostOd => dateTime().nullable()();

  /// Konec platnosti. Prázdné = platí bez omezení.
  DateTimeColumn get platnostDo => dateTime().nullable()();

  /// Cesta k PDF nebo fotce dokladu v úložišti aplikace.
  TextColumn get soubor => text().nullable()();
  TextColumn get poznamka => text().nullable()();
}

/// Plán lovu: počet kusů pro honitbu, hospodářský rok, druh a řádek plánu
/// (od verze schématu 5). Řádky popisuje `plan_lovu.dart`.
@DataClassName('PolozkaPlanuLovu')
class PlanLovuTabulka extends Table with _Casy {
  @override
  String get tableName => 'plan_lovu';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get honitbaId => integer().references(Honitby, #id, onDelete: KeyAction.cascade)();

  /// Rok, ve kterém hospodářský rok začíná (2026 = 1. 4. 2026 – 31. 3. 2027).
  IntColumn get sezona => integer()();
  TextColumn get druh => text()();
  TextColumn get polozka => text()();
  IntColumn get kusu => integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {honitbaId, sezona, druh, polozka},
  ];
}

@DriftDatabase(
  tables: [
    Honitby,
    Zony,
    ZarizeniTabulka,
    DoplneniTabulka,
    Plomby,
    Ulovky,
    VysetreniTabulka,
    NalozeniTabulka,
    Doklady,
    PlanLovuTabulka,
  ],
)
class Databaze extends _$Databaze {
  Databaze([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'lovecka_appka'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, z, na) async {
      if (z < 2) await m.addColumn(honitby, honitby.vymeraHa);
      if (z < 3) {
        for (final sloupec in [
          honitby.uzivatelNazev,
          honitby.uzivatelAdresa,
          honitby.uzivatelPsc,
          honitby.uzivatelIc,
          honitby.uzivatelDic,
          honitby.uzivatelTelefon,
          honitby.uzivatelEmail,
          honitby.okres,
        ]) {
          await m.addColumn(honitby, sloupec);
        }
        await m.createTable(plomby);
        await m.createTable(ulovky);
        await m.createTable(vysetreniTabulka);
        await m.createTable(nalozeniTabulka);
      }
      if (z < 4) {
        await m.addColumn(honitby, honitby.barva);
        await m.createTable(doklady);
      }
      if (z < 5) {
        // Sloupec může existovat i ve verzi 4, když se mezitím nainstalovalo
        // testovací sestavení se starší databází.
        final sloupce = await customSelect('PRAGMA table_info(ulovky)').get();
        if (!sloupce.any((r) => r.read<String>('name') == 'vekova_trida')) {
          await m.addColumn(ulovky, ulovky.vekovaTrida);
        }
        await m.createTable(planLovuTabulka);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // První testovací sestavení plánu mělo pro lončáka vlastní řádek.
      await customStatement("UPDATE OR IGNORE plan_lovu SET polozka = 'samec1' WHERE polozka = 'loncak'");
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

  Future<void> upravZarizeni(int id, ZarizeniTabulkaCompanion zmeny) =>
      (update(zarizeniTabulka)..where((t) => t.id.equals(id))).write(zmeny.copyWith(zmeneno: Value(DateTime.now())));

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
  /// její hranice (např. po změně zakreslení). Údaje uživatele z NLI doplní
  /// jen tam, kde zatím nic není (ručně zadané se nepřepíšou).
  Future<int> ulozHonitbu({
    required String nazev,
    required String kod,
    required String hraniceGeojson,
    double? vymeraHa,
    String? uzivatelNazev,
    String? uzivatelAdresa,
    String? uzivatelPsc,
    String? uzivatelIc,
  }) async {
    final existujici = await (select(honitby)..where((t) => t.kod.equals(kod))).getSingleOrNull();
    Value<String?> doplnit(String? stavajici, String? nova) =>
        (stavajici == null || stavajici.trim().isEmpty) && nova != null ? Value(nova) : const Value.absent();
    if (existujici != null) {
      await (update(honitby)..where((t) => t.id.equals(existujici.id))).write(
        HonitbyCompanion(
          nazev: Value(nazev),
          hraniceGeojson: Value(hraniceGeojson),
          vymeraHa: Value(vymeraHa),
          uzivatelNazev: doplnit(existujici.uzivatelNazev, uzivatelNazev),
          uzivatelAdresa: doplnit(existujici.uzivatelAdresa, uzivatelAdresa),
          uzivatelPsc: doplnit(existujici.uzivatelPsc, uzivatelPsc),
          uzivatelIc: doplnit(existujici.uzivatelIc, uzivatelIc),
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
        uzivatelNazev: Value(uzivatelNazev),
        uzivatelAdresa: Value(uzivatelAdresa),
        uzivatelPsc: Value(uzivatelPsc),
        uzivatelIc: Value(uzivatelIc),
      ),
    );
  }

  /// Uloží honitbu stažené z NLI i s údaji uživatele.
  Future<int> ulozHonitbuZNli(DetailHonitby d) => ulozHonitbu(
    nazev: d.nazev,
    kod: d.kod,
    hraniceGeojson: d.tvar.toGeojson(),
    vymeraHa: d.vymeraHa,
    uzivatelNazev: d.uzivatel?.nazev,
    uzivatelAdresa: d.uzivatel?.adresa,
    uzivatelPsc: d.uzivatel?.psc,
    uzivatelIc: d.uzivatel?.ic,
  );

  Future<void> smazHonitbu(int id) => (delete(honitby)..where((t) => t.id.equals(id))).go();

  Future<void> upravHonitbu(int id, HonitbyCompanion zmeny) =>
      (update(honitby)..where((t) => t.id.equals(id))).write(zmeny.copyWith(zmeneno: Value(DateTime.now())));

  // Plomby

  Stream<List<Plomba>> sledujPlomby() =>
      (select(plomby)..orderBy([(t) => OrderingTerm.desc(t.rok), (t) => OrderingTerm.asc(t.cislo)])).watch();

  /// Přidá řadu plomb, např. čísla 101 až 120. Čísla se ukládají jako text,
  /// aby se zachovaly úvodní nuly (0101).
  Future<int> pridejPlomby({String? serie, required String od, String? doCisla, required int rok, String? druh}) async {
    final cisla = <String>[];
    final a = int.tryParse(od);
    final b = doCisla == null || doCisla.isEmpty ? a : int.tryParse(doCisla);
    if (a != null && b != null && b >= a && b - a < 1000) {
      for (var i = a; i <= b; i++) {
        cisla.add(i.toString().padLeft(od.length, '0'));
      }
    } else {
      cisla.add(od);
    }
    await batch((d) {
      d.insertAll(plomby, [
        for (final c in cisla) PlombyCompanion.insert(serie: Value(serie), cislo: c, rok: rok, druh: Value(druh)),
      ]);
    });
    return cisla.length;
  }

  Future<void> nastavStavPlomby(int id, StavPlomby stav) => (update(
    plomby,
  )..where((t) => t.id.equals(id))).write(PlombyCompanion(stav: Value(stav), zmeneno: Value(DateTime.now())));

  Future<void> smazPlombu(int id) => (delete(plomby)..where((t) => t.id.equals(id))).go();

  // Úlovky

  Stream<List<Ulovek>> sledujUlovky() => (select(ulovky)..orderBy([(t) => OrderingTerm.desc(t.datum)])).watch();

  Stream<Ulovek?> sledujUlovek(int id) => (select(ulovky)..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Uloží úlovek. Přidělená plomba se označí jako použitá, předchozí
  /// plomba (při úpravě) se vrátí mezi volné.
  Future<int> ulozUlovek(UlovkyCompanion data, {int? id}) => transaction(() async {
    int? puvodniPlomba;
    if (id != null) {
      puvodniPlomba = (await (select(ulovky)..where((t) => t.id.equals(id))).getSingle()).plombaId;
    }
    final novaPlomba = data.plombaId.present ? data.plombaId.value : puvodniPlomba;
    if (puvodniPlomba != null && puvodniPlomba != novaPlomba) {
      await nastavStavPlomby(puvodniPlomba, StavPlomby.volna);
    }
    if (novaPlomba != null) await nastavStavPlomby(novaPlomba, StavPlomby.pouzita);
    if (id == null) return into(ulovky).insert(data);
    await (update(ulovky)..where((t) => t.id.equals(id))).write(data.copyWith(zmeneno: Value(DateTime.now())));
    return id;
  });

  Future<void> smazUlovek(int id) => transaction(() async {
    final u = await (select(ulovky)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (u?.plombaId != null) await nastavStavPlomby(u!.plombaId!, StavPlomby.volna);
    await (delete(ulovky)..where((t) => t.id.equals(id))).go();
  });

  // Vyšetření a naložení

  Stream<List<Vysetreni>> sledujVysetreni() =>
      (select(vysetreniTabulka)..orderBy([(t) => OrderingTerm.desc(t.odebrano)])).watch();

  Future<int> ulozVysetreni(VysetreniTabulkaCompanion data, {int? id}) async {
    if (id == null) return into(vysetreniTabulka).insert(data);
    await (update(
      vysetreniTabulka,
    )..where((t) => t.id.equals(id))).write(data.copyWith(zmeneno: Value(DateTime.now())));
    return id;
  }

  Future<void> smazVysetreni(int id) => (delete(vysetreniTabulka)..where((t) => t.id.equals(id))).go();

  Stream<List<Nalozeni>> sledujNalozeni() =>
      (select(nalozeniTabulka)..orderBy([(t) => OrderingTerm.desc(t.datum)])).watch();

  Future<int> ulozNalozeni(NalozeniTabulkaCompanion data, {int? id}) async {
    if (id == null) return into(nalozeniTabulka).insert(data);
    await (update(nalozeniTabulka)..where((t) => t.id.equals(id))).write(data.copyWith(zmeneno: Value(DateTime.now())));
    return id;
  }

  Future<void> smazNalozeni(int id) => (delete(nalozeniTabulka)..where((t) => t.id.equals(id))).go();

  // Doplnění zařízení

  Stream<List<Doplneni>> sledujDoplneni() =>
      (select(doplneniTabulka)..orderBy([(t) => OrderingTerm.desc(t.datum)])).watch();

  Future<int> ulozDoplneni(DoplneniTabulkaCompanion data, {int? id}) async {
    if (id == null) return into(doplneniTabulka).insert(data);
    await (update(doplneniTabulka)..where((t) => t.id.equals(id))).write(data.copyWith(zmeneno: Value(DateTime.now())));
    return id;
  }

  Future<void> smazDoplneni(int id) => (delete(doplneniTabulka)..where((t) => t.id.equals(id))).go();

  // Doklady

  Stream<List<Doklad>> sledujDoklady() =>
      (select(doklady)..orderBy([
            (t) => OrderingTerm(expression: t.platnostDo, nulls: NullsOrder.last),
            (t) => OrderingTerm.asc(t.typ),
          ]))
          .watch();

  Future<int> ulozDoklad(DokladyCompanion data, {int? id}) async {
    if (id == null) return into(doklady).insert(data);
    await (update(doklady)..where((t) => t.id.equals(id))).write(data.copyWith(zmeneno: Value(DateTime.now())));
    return id;
  }

  Future<void> smazDoklad(int id) => (delete(doklady)..where((t) => t.id.equals(id))).go();

  // Plán lovu

  Stream<List<PolozkaPlanuLovu>> sledujPlanLovu() => select(planLovuTabulka).watch();

  /// Nahradí plán jednoho druhu. Prázdný plán druh z plánu odstraní.
  Future<void> ulozPlanDruhu({
    required int honitbaId,
    required int sezona,
    required String druh,
    required Map<String, int> kusy,
  }) => transaction(() async {
    await (delete(
      planLovuTabulka,
    )..where((t) => t.honitbaId.equals(honitbaId) & t.sezona.equals(sezona) & t.druh.equals(druh))).go();
    for (final MapEntry(key: polozka, value: pocet) in kusy.entries) {
      if (pocet <= 0) continue;
      await into(planLovuTabulka).insert(
        PlanLovuTabulkaCompanion.insert(
          honitbaId: honitbaId,
          sezona: sezona,
          druh: druh,
          polozka: polozka,
          kusu: pocet,
        ),
      );
    }
  });

  /// Zkopíruje plán z předchozího hospodářského roku jako výchozí bod.
  Future<void> prevezmiPlan({required int honitbaId, required int zeSezony, required int doSezony}) =>
      transaction(() async {
        final puvodni = await (select(
          planLovuTabulka,
        )..where((t) => t.honitbaId.equals(honitbaId) & t.sezona.equals(zeSezony))).get();
        for (final p in puvodni) {
          await into(planLovuTabulka).insert(
            PlanLovuTabulkaCompanion.insert(
              honitbaId: honitbaId,
              sezona: doSezony,
              druh: p.druh,
              polozka: p.polozka,
              kusu: p.kusu,
            ),
          );
        }
      });
}
