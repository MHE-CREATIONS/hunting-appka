/// Lokální databáze v telefonu: otevření, migrace, čtení a zápisy.
///
/// Všechno se ukládá hned do telefonu a funguje bez signálu. Tabulky jsou
/// popsané v `tabulky.dart`.
///
/// Konvence názvů:
///  - `sleduj…` vrací Stream, který po každé změně tabulky pošle nový seznam.
///    Obrazovky ho čtou přes providery v `providers.dart`, nikdy přímo.
///  - `uloz…` vloží nový záznam, nebo s vyplněným `id` upraví existující.
///  - `uprav…` změní jen zadané sloupce, `smaz…` maže natrvalo.
library;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../core/formaty.dart';
import '../core/geo.dart';
import 'nli/nli_klient.dart';
import 'tabulky.dart';
import 'typy.dart';

part 'databaze.g.dart';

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
    KontaktyHoniteb,
    TeritoriaTabulka,
  ],
)
class Databaze extends _$Databaze {
  Databaze([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'lovecka_appka'));

  @override
  int get schemaVersion => 7;

  /// Převod databáze ze starší verze aplikace. Kroky jdou po sobě, takže
  /// telefon s verzí 2 projde postupně 3, 4, 5, 6 i 7. Hotové kroky už neměňte, jen přidávejte.
  ///
  /// Testovací sestavení se instalují přes sebe i pozpátku. Starší sestavení
  /// přitom jen sníží číslo verze a nové sloupce v souboru nechá. Krok proto
  /// může narazit na sloupec, který už existuje, a [_pridejSloupec] ho přeskočí.
  /// `createTable` totéž řeší sám (CREATE TABLE IF NOT EXISTS).
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, z, na) async {
      if (z < 2) await _pridejSloupec(m, honitby, honitby.vymeraHa);
      if (z < 3) {
        // Uživatel honitby (pro objednávku na SVÚ) a celá evidence úlovků.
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
          await _pridejSloupec(m, honitby, sloupec);
        }
        await m.createTable(plomby);
        await m.createTable(ulovky);
        await m.createTable(vysetreniTabulka);
        await m.createTable(nalozeniTabulka);
      }
      if (z < 4) {
        await _pridejSloupec(m, honitby, honitby.barva);
        await m.createTable(doklady);
      }
      if (z < 5) {
        await _pridejSloupec(m, ulovky, ulovky.vekovaTrida);
        await m.createTable(planLovuTabulka);
      }
      if (z < 6) await m.createTable(kontaktyHoniteb);
      if (z < 7) await m.createTable(teritoriaTabulka);
    },
    beforeOpen: (details) async {
      // SQLite kontrolu vazeb (cascade, setNull) sám nezapíná.
      await customStatement('PRAGMA foreign_keys = ON');
      // První testovací sestavení plánu mělo pro lončáka vlastní řádek.
      await customStatement("UPDATE OR IGNORE plan_lovu SET polozka = 'samec1' WHERE polozka = 'loncak'");
    },
  );

  Future<void> _pridejSloupec(Migrator m, TableInfo<Table, Object?> tabulka, GeneratedColumn sloupec) async {
    final existujici = await customSelect('PRAGMA table_info(${tabulka.actualTableName})').get();
    if (existujici.any((r) => r.read<String>('name') == sloupec.name)) return;
    await m.addColumn(tabulka, sloupec);
  }

  // Údržba (volá ji `udrzba.dart`)

  /// Názvy všech příloh, na které odkazuje nějaký záznam. Jen názvy bez složky:
  /// na iPhonu se cesta ke složce aplikace po aktualizaci mění.
  Future<Set<String>> pouzitePrilohy() async {
    final radky = await customSelect(
      'SELECT soubor AS cesta FROM doklady WHERE soubor IS NOT NULL '
      'UNION SELECT protokol_soubor FROM vysetreni WHERE protokol_soubor IS NOT NULL '
      'UNION SELECT doklad FROM nalozeni WHERE doklad IS NOT NULL',
    ).get();
    return {for (final r in radky) r.read<String>('cesta').split('/').last};
  }

  /// Vrátí telefonu místo po smazaných záznamech. SQLite ho jinak drží
  /// v souboru dál. Přepisuje celý soubor, proto až od [odBajtu] volného místa.
  Future<bool> zmensiSoubor({int odBajtu = 512 * 1024}) async {
    Future<int> pragma(String nazev) async => (await customSelect('PRAGMA $nazev').getSingle()).read<int>(nazev);
    final volne = await pragma('freelist_count') * await pragma('page_size');
    if (volne < odBajtu) return false;
    await customStatement('VACUUM');
    return true;
  }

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

  // Teritoria zvěře

  Stream<List<Teritorium>> sledujTeritoria() =>
      (select(teritoriaTabulka)..orderBy([(t) => OrderingTerm.asc(t.druh), (t) => OrderingTerm.asc(t.id)])).watch();

  Future<int> ulozTeritorium(TeritoriaTabulkaCompanion data, {int? id}) async {
    if (id == null) return into(teritoriaTabulka).insert(data);
    await (update(
      teritoriaTabulka,
    )..where((t) => t.id.equals(id))).write(data.copyWith(zmeneno: Value(DateTime.now())));
    return id;
  }

  Future<void> smazTeritorium(int id) => (delete(teritoriaTabulka)..where((t) => t.id.equals(id))).go();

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
    final existujici =
        await (select(honitby)
              ..where((t) => t.kod.equals(kod))
              // Kód jde přepsat i ručně, takže ho můžou mít dvě honitby.
              ..limit(1))
            .getSingleOrNull();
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
  Future<int> ulozHonitbuZNli(DetailHonitby d) => transaction(() async {
    await ulozKontaktZNli(d);
    var hranice = d.tvar.toGeojson();
    // Obrys z mapy (náhrada při výpadku NLI) nepřepíše hranici, která s ním
    // souhlasí, protože ta uložená může být přesná. Jinou hranici opraví.
    if (d.zMapy) {
      final stavajici =
          await (select(honitby)
                ..where((t) => t.kod.equals(d.kod))
                ..limit(1))
              .getSingleOrNull();
      final puvodni = stavajici?.hraniceGeojson;
      if (puvodni != null && _skoroStejne(Polygon.zGeojson(puvodni), d.tvar)) hranice = puvodni;
    }
    return ulozHonitbu(
      nazev: d.nazev,
      kod: d.kod,
      hraniceGeojson: hranice,
      vymeraHa: d.vymeraHa,
      uzivatelNazev: d.uzivatel?.nazev,
      uzivatelAdresa: d.uzivatel?.adresa,
      uzivatelPsc: d.uzivatel?.psc,
      uzivatelIc: d.uzivatel?.ic,
    );
  });

  /// Plocha se liší nejvýš o 2 % a okraje nejvýš o tisícinu stupně (100 m).
  static bool _skoroStejne(Polygon a, Polygon b) {
    final o = a.obalka, p = b.obalka;
    return (a.plochaHa - b.plochaHa).abs() < b.plochaHa * 0.02 &&
        [o.jih - p.jih, o.sever - p.sever, o.zapad - p.zapad, o.vychod - p.vychod].every((r) => r.abs() < 0.001);
  }

  Future<void> smazHonitbu(int id) => (delete(honitby)..where((t) => t.id.equals(id))).go();

  Future<void> upravHonitbu(int id, HonitbyCompanion zmeny) =>
      (update(honitby)..where((t) => t.id.equals(id))).write(zmeny.copyWith(zmeneno: Value(DateTime.now())));

  // Kontakty na honitby

  Stream<List<KontaktHonitby>> sledujKontakty() => (select(
    kontaktyHoniteb,
  )..orderBy([(t) => OrderingTerm.asc(t.honitbaNazev), (t) => OrderingTerm.asc(t.id)])).watch();

  Future<int> ulozKontakt(KontaktyHonitebCompanion data, {int? id}) async {
    if (id == null) return into(kontaktyHoniteb).insert(data);
    await (update(kontaktyHoniteb)..where((t) => t.id.equals(id))).write(data.copyWith(zmeneno: Value(DateTime.now())));
    return id;
  }

  Future<void> smazKontakt(int id) => (delete(kontaktyHoniteb)..where((t) => t.id.equals(id))).go();

  /// Uloží kontaktní osobu z NLI. Dřívější údaj z NLI nahradí, ručně zadané
  /// kontakty nechá být a stejné číslo nepřidá podruhé.
  Future<void> ulozKontaktZNli(DetailHonitby d) => transaction(() async {
    final k = d.kontakt;
    if (k == null) return;
    final stavajici = await (select(kontaktyHoniteb)..where((t) => t.honitbaKod.equals(d.kod))).get();
    final cislo = telefonniCislo(k.telefon);
    if (cislo != null && stavajici.any((s) => !s.zNli && telefonniCislo(s.telefon) == cislo)) return;
    await ulozKontakt(
      KontaktyHonitebCompanion.insert(
        honitbaKod: d.kod,
        honitbaNazev: d.nazev,
        role: RoleKontaktu.uzivatel,
        jmeno: Value(k.jmeno),
        organizace: Value(d.uzivatel?.nazev),
        telefon: Value(k.telefon),
        email: Value(k.email),
        zNli: const Value(true),
      ),
      id: stavajici.where((s) => s.zNli).firstOrNull?.id,
    );
  });

  // Plomby

  Stream<List<Plomba>> sledujPlomby() =>
      (select(plomby)..orderBy([(t) => OrderingTerm.desc(t.rok), (t) => OrderingTerm.asc(t.cislo)])).watch();

  /// Přidá řadu plomb, např. čísla 101 až 120. Čísla se ukládají jako text,
  /// aby se zachovaly úvodní nuly (0101). Plomby, které už v evidenci jsou
  /// (stejná série, číslo a rok), přeskočí. Vrací počet přidaných.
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
    final evidovane = {
      for (final p in await (select(plomby)..where((t) => t.rok.equals(rok))).get())
        if (p.serie == serie) p.cislo,
    };
    cisla.removeWhere(evidovane.contains);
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
