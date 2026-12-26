import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/doby_lovu.dart';
import 'package:lovecka_appka/data/plan_lovu.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/data/zverina.dart';
import 'package:lovecka_appka/features/plan_lovu/plan_lovu_screen.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('cs'));

  group('pravidla plánu', () {
    test('hospodářský rok začíná 1. 4.', () {
      expect(sezonaDne(DateTime(2027, 3, 31)), 2026);
      expect(sezonaDne(DateTime(2027, 4, 1)), 2027);
      expect(nazevSezony(2026), '2026/27');
      expect(nazevSezony(2099), '2099/00');
    });

    test('zbývající dny počítají i dnešek a jen v běžícím roce', () {
      expect(zbyvaDni(2026, DateTime(2027, 3, 31, 23)), 1);
      expect(zbyvaDni(2026, DateTime(2026, 12, 26)), 96);
      expect(zbyvaDni(2025, DateTime(2026, 12, 26)), isNull);
    });

    test('řádky plánu mají u každého druhu jedinečné klíče', () {
      for (final druh in druhyZvere) {
        final klice = polozkyPlanu(druh).map((p) => p.klic).toList();
        expect(klice, isNotEmpty, reason: druh);
        expect(klice.toSet().length, klice.length, reason: druh);
      }
      expect(polozkyPlanu('Srnec obecný').map((p) => p.nazev), [
        'Srnec I. třída',
        'Srnec II. třída',
        'Srnec III. třída',
        'Srna',
        'Srnče',
      ]);
      expect(polozkyPlanu('Prase divoké').map((p) => p.klic), ['samec1', 'samec2', 'samec3', 'samice', 'mlade']);
      expect(polozkyPlanu('Zajíc polní').single.klic, 'celkem');
    });
  });

  group('s databází', () {
    late Databaze db;
    late int h;

    setUp(() async {
      db = Databaze(NativeDatabase.memory());
      h = await db.ulozHonitbu(nazev: 'Bukový vrch', kod: 'CZ1', hraniceGeojson: '{}');
    });
    tearDown(() => db.close());

    Future<int> ulovek(
      String druh, {
      String? kategorie,
      Pohlavi pohlavi = Pohlavi.neurceno,
      int? trida,
      DateTime? datum,
      ZpusobUlovku zpusob = ZpusobUlovku.individualni,
      int? honitba,
    }) => db.ulozUlovek(
      UlovkyCompanion.insert(
        datum: datum ?? DateTime(2026, 9, 1),
        druh: druh,
        honitbaId: Value(honitba ?? h),
        kategorie: Value(kategorie),
        pohlavi: Value(pohlavi),
        vekovaTrida: Value(trida),
        zpusob: Value(zpusob),
      ),
    );

    Future<List<PlneniDruhu>> plneni([int sezona = 2026]) async => plneniPlanu(
      honitbaId: h,
      sezona: sezona,
      plan: await db.sledujPlanLovu().first,
      ulovky: await db.sledujUlovky().first,
    );

    test('počítá kusy do řádků, nezařazené jen do součtu druhu', () async {
      await db.ulozPlanDruhu(
        honitbaId: h,
        sezona: 2026,
        druh: 'Srnec obecný',
        kusy: {'samec1': 2, 'samec3': 1, 'samice': 3, 'mlade': 4},
      );
      await ulovek('Srnec obecný', kategorie: 'srnec', pohlavi: Pohlavi.samec, trida: 1);
      await ulovek('Srnec obecný', kategorie: 'srnec', pohlavi: Pohlavi.samec); // bez třídy
      await ulovek('Srnec obecný', kategorie: 'srnče', pohlavi: Pohlavi.samec, zpusob: ZpusobUlovku.nalezeny);
      await ulovek('Srnec obecný', pohlavi: Pohlavi.samice, zpusob: ZpusobUlovku.dohledavka);
      await ulovek('Srnec obecný', kategorie: 'srna', datum: DateTime(2026, 3, 31)); // minulý rok
      await ulovek('Liška obecná');

      final v = await plneni();
      final srnci = v.firstWhere((d) => d.druh == 'Srnec obecný');
      expect(srnci.plan, 10);
      expect(srnci.uloveno, 4);
      expect(
        {for (final p in srnci.polozky) p.polozka.klic: p.uloveno},
        {'samec1': 1, 'samec2': 0, 'samec3': 0, 'samice': 1, 'mlade': 1},
      );
      expect(srnci.nezarazeno.length, 1);
      expect(srnci.nalezeno, 1);
      expect(srnci.dohledano, 1);
      final liska = v.firstWhere((d) => d.druh == 'Liška obecná');
      expect((liska.plan, liska.uloveno, liska.skupina), (0, 1, SkupinaZvere.srstnata));
    });

    test('lončák se počítá podle pohlaví jako v tiskopisu Mysl 1', () async {
      await ulovek('Prase divoké', kategorie: 'lončák', pohlavi: Pohlavi.samec);
      await ulovek('Prase divoké', kategorie: 'lončák', pohlavi: Pohlavi.samice);
      await ulovek('Prase divoké', kategorie: 'lončák');
      await ulovek('Prase divoké', kategorie: 'sele', pohlavi: Pohlavi.samec);
      final prase = (await plneni()).single;
      expect(
        {for (final p in prase.polozky) p.polozka.klic: p.uloveno},
        {'samec1': 1, 'samec2': 0, 'samec3': 0, 'samice': 1, 'mlade': 1},
      );
      expect(prase.nezarazeno.length, 1);
    });

    test('sele, lončák a krocan mají období od 25. 4., ostatní od 1. 4.', () async {
      final d = DateTime(2027, 4, 24);
      Future<int> sezona(String druh, String kategorie, Pohlavi p, [DateTime? datum]) async {
        final id = await ulovek(druh, kategorie: kategorie, pohlavi: p, datum: datum ?? d);
        return sezonaKusu((await db.sledujUlovek(id).first)!);
      }

      expect(await sezona('Prase divoké', 'sele', Pohlavi.neurceno), 2026);
      expect(await sezona('Prase divoké', 'lončák', Pohlavi.samec), 2026);
      expect(await sezona('Prase divoké', 'lončák', Pohlavi.samice), 2026);
      expect(await sezona('Krocan divoký', 'krůta', Pohlavi.samice), 2026);
      expect(await sezona('Prase divoké', 'bachyně', Pohlavi.samice), 2027);
      expect(await sezona('Srnec obecný', 'srnče', Pohlavi.samice), 2027);
      expect(await sezona('Prase divoké', 'sele', Pohlavi.samec, DateTime(2027, 4, 25)), 2027);
    });

    test('kusy z jiné honitby se nepočítají', () async {
      final jina = await db.ulozHonitbu(nazev: 'Jiná', kod: 'CZ2', hraniceGeojson: '{}');
      await ulovek('Liška obecná', honitba: jina);
      expect(await plneni(), isEmpty);
    });

    test('uložení nahradí plán druhu, nuly se neukládají, převzetí a smazání honitby', () async {
      await db.ulozPlanDruhu(honitbaId: h, sezona: 2025, druh: 'Muflon', kusy: {'samec1': 2, 'samice': 0});
      await db.ulozPlanDruhu(honitbaId: h, sezona: 2025, druh: 'Muflon', kusy: {'samec1': 5});
      expect((await db.sledujPlanLovu().first).single.kusu, 5);
      await db.prevezmiPlan(honitbaId: h, zeSezony: 2025, doSezony: 2026);
      expect((await plneni()).single.plan, 5);
      await db.ulozPlanDruhu(honitbaId: h, sezona: 2026, druh: 'Muflon', kusy: const {});
      expect(await plneni(), isEmpty);
      await db.smazHonitbu(h);
      expect(await db.sledujPlanLovu().first, isEmpty);
    });

    testWidgets('zadání plánu na obrazovce', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      Future<void> pockej() async {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pumpAndSettle();
      }

      await tester.runAsync(
        () => tester.pumpWidget(
          ProviderScope(
            overrides: [databazeProvider.overrideWithValue(db)],
            child: MaterialApp(theme: motivPro(Motiv.tmavy), home: const PlanLovuScreen()),
          ),
        ),
      );
      await pockej();
      expect(find.textContaining('zatím není plán'), findsOneWidget);
      await tester.tap(find.text('Přidat druh'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Srnec obecný'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('plan-samec1')), '3');
      await tester.tap(find.byTooltip('Přidat: Srna'));
      await tester.pump();
      expect(find.text('Celkem 4'), findsOneWidget);
      await tester.ensureVisible(find.text('Uložit'));
      await tester.runAsync(() => tester.tap(find.text('Uložit')));
      await pockej();
      expect(find.text('0 / 4'), findsOneWidget);
      expect(find.text('zbývá 4'), findsOneWidget);
      // Velké písmo v telefonu nesmí přetéct.
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  test('přechod z verze 4 zachová úlovky', () async {
    final slozka = await Directory.systemTemp.createTemp('plan_lovu');
    addTearDown(() => slozka.delete(recursive: true));
    final soubor = File('${slozka.path}/db.sqlite');
    var db = Databaze(NativeDatabase(soubor));
    await db.ulozUlovek(UlovkyCompanion.insert(datum: DateTime(2026, 9, 1), druh: 'Muflon'));
    // Vrátí soubor do podoby verze 4.
    await db.customStatement('ALTER TABLE ulovky DROP COLUMN vekova_trida');
    await db.customStatement('DROP TABLE plan_lovu');
    await db.customStatement('PRAGMA user_version = 4');
    await db.close();
    db = Databaze(NativeDatabase(soubor));
    final u = (await db.sledujUlovky().first).single;
    expect((u.druh, u.vekovaTrida), ('Muflon', null));
    expect(await db.sledujPlanLovu().first, isEmpty);
    await db.close();
  });

  test('návrat ze staršího testovacího sestavení nerozbije databázi', () async {
    final slozka = await Directory.systemTemp.createTemp('plan_lovu');
    addTearDown(() => slozka.delete(recursive: true));
    final soubor = File('${slozka.path}/db.sqlite');
    var db = Databaze(NativeDatabase(soubor));
    final h = await db.ulozHonitbu(nazev: 'Bukový vrch', kod: 'CZ1', hraniceGeojson: '{}');
    await db.ulozPlanDruhu(honitbaId: h, sezona: 2026, druh: 'Prase divoké', kusy: {'loncak': 2});
    // Starší sestavení jen přepíše číslo verze, tabulky zůstanou.
    await db.customStatement('PRAGMA user_version = 4');
    await db.close();
    db = Databaze(NativeDatabase(soubor));
    final radek = (await db.sledujPlanLovu().first).single;
    expect((radek.polozka, radek.kusu), ('samec1', 2)); // převod dřívějšího řádku lončáka
    await db.close();
  });
}
