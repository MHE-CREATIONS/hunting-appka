import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/data/teritoria.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/features/mapa/mapa_stav.dart';
import 'package:lovecka_appka/features/mapa/teritoria_vrstva.dart';
import 'package:lovecka_appka/features/mapa/teritorium_sheet.dart';
import 'package:lovecka_appka/features/mapa/vrstvy_sheet.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Čtverec zhruba 1 × 1 km (100 ha), jihozápadní roh v zadaném bodě.
List<Souradnice> ctverec(double lat, double lon) => [
  (lat: lat, lon: lon),
  (lat: lat, lon: lon + 0.01411),
  (lat: lat + 0.00898, lon: lon + 0.01411),
  (lat: lat + 0.00898, lon: lon),
];

TeritoriaTabulkaCompanion teritorium(String druh, List<Souradnice> obvod, {ObdobiTeritoria? obdobi}) =>
    TeritoriaTabulkaCompanion.insert(
      druh: druh,
      polygonGeojson: Polygon([obvod]).toGeojson(),
      obdobi: Value.absentIfNull(obdobi),
    );

UlovkyCompanion ulovek(String druh, {double? lat, double? lon}) =>
    UlovkyCompanion.insert(datum: DateTime(2026, 12, 1), druh: druh, lat: Value(lat), lon: Value(lon));

void main() {
  test('křížení obvodu se pozná, i přes jeho začátek', () {
    final c = ctverec(50.5, 14.5);
    expect(obvodSeKrizi(const []), isFalse);
    expect(obvodSeKrizi(c.sublist(0, 3)), isFalse);
    expect(obvodSeKrizi(c), isFalse);
    expect(obvodSeKrizi([c[0], c[2], c[1], c[3]]), isTrue);
    expect(obvodSeKrizi([c[0], c[1], c[3], c[2]]), isTrue);
  });

  test('každý druh spárkaté zvěře má vlastní barvu a krátký název', () {
    expect(druhySparkate, hasLength(9));
    expect({for (final d in druhySparkate) barvaDruhu(d)}, hasLength(9));
    expect(druhySparkate.map(barvaDruhu), isNot(contains(barvaDruhu('neznámý'))));
    expect({for (final d in druhySparkate) kratkyDruh(d)}, hasLength(9));
  });

  group('s databází', () {
    late Databaze db;
    late SharedPreferences nastaveni;

    setUp(() async {
      db = Databaze(NativeDatabase.memory());
      SharedPreferences.setMockInitialValues({});
      nastaveni = await SharedPreferences.getInstance();
    });
    tearDown(() => db.close());

    test('uložení, úprava bez změny obvodu a smazání', () async {
      final id = await db.ulozTeritorium(teritorium('Muflon', ctverec(50.5, 14.5)));
      final puvodni = (await db.sledujTeritoria().first).single;
      expect(puvodni.obdobi, ObdobiTeritoria.celorocne);
      expect(puvodni.tvar.plochaHa, closeTo(100, 1));

      await db.ulozTeritorium(const TeritoriaTabulkaCompanion(druh: Value('Srnec obecný')), id: id);
      final t = (await db.sledujTeritoria().first).single;
      expect(t.druh, 'Srnec obecný');
      expect(t.polygonGeojson, puvodni.polygonGeojson);

      await db.smazTeritorium(id);
      expect(await db.sledujTeritoria().first, isEmpty);
    });

    test('na mapu jde jen zapnutý druh a úlovky spárkaté s polohou', () async {
      await db.ulozTeritorium(teritorium('Srnec obecný', ctverec(50.5, 14.5), obdobi: ObdobiTeritoria.zima));
      await db.ulozTeritorium(teritorium('Prase divoké', ctverec(50.5, 14.5)));
      await db.ulozUlovek(ulovek('Srnec obecný', lat: 50.504, lon: 14.507));
      await db.ulozUlovek(ulovek('Srnec obecný', lat: 50.6, lon: 14.507));
      await db.ulozUlovek(ulovek('Srnec obecný'));
      await db.ulozUlovek(ulovek('Liška obecná', lat: 50.504, lon: 14.507));
      final teritoria = await db.sledujTeritoria().first;
      final ulovky = await db.sledujUlovky().first;
      expect({for (final t in teritoria) t.druh: ulovenoVTeritoriu(t, ulovky)}, {'Srnec obecný': 1, 'Prase divoké': 0});

      List<Map<String, dynamic>> prvky(NastaveniMapy n) =>
          ((jsonDecode(jsonEncode(teritoriaGeojson(teritoria, ulovky, n))) as Map)['features'] as List).cast();
      Iterable<Object?> popisky(NastaveniMapy n) => prvky(n).map((p) => (p['properties'] as Map)['popisek']).nonNulls;
      int tecky(NastaveniMapy n) => prvky(n).where((p) => (p['properties'] as Map)['ulovek'] == true).length;

      const vse = NastaveniMapy();
      expect(popisky(vse), unorderedEquals(['Srnec\nzima', 'Prase']));
      expect(tecky(vse), 2);
      final bezSrnce = vse.copyWith(skryteDruhy: {'Srnec obecný'});
      expect(popisky(bezSrnce), ['Prase']);
      expect(tecky(bezSrnce), 0);
      expect(prvky(vse.copyWith(teritoria: false)), isEmpty);
    });

    Future<ProviderContainer> nacti(WidgetTester tester, Widget telo) async {
      late ProviderContainer kontejner;
      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [databazeProvider.overrideWithValue(db), nastaveniProvider.overrideWithValue(nastaveni)],
            child: MaterialApp(
              theme: motivPro(Motiv.tmavy),
              home: Scaffold(body: telo),
            ),
          ),
        );
        kontejner = ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      return kontejner;
    }

    /// Drift běží mimo falešný čas testu, proto runAsync.
    Future<void> klepni(WidgetTester tester, Finder co) async {
      await tester.ensureVisible(co);
      await tester.runAsync(() async {
        await tester.tap(co);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          await Future<void>.delayed(const Duration(milliseconds: 40));
        }
      });
      await tester.pump(const Duration(seconds: 1));
    }

    Future<List<Teritorium>> ulozena(WidgetTester tester) async =>
        (await tester.runAsync(() => db.sledujTeritoria().first))!;

    Future<void> konec(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('kreslení: zkřížený obvod uložit nejde, po opravě ano a druh se ukáže', (tester) async {
      final k = await nacti(tester, const Align(alignment: Alignment.bottomCenter, child: PanelKresleni()));
      // Skrytý druh se po uložení musí na mapě zapnout.
      k.read(nastaveniMapyProvider.notifier).nastav(const NastaveniMapy(skryteDruhy: {'Prase divoké'}));
      final kresleni = k.read(kresleniProvider.notifier)..zacni();
      final c = ctverec(50.5, 14.5);
      [c[0], c[1], c[3], c[2]].forEach(kresleni.pridej);
      await tester.pump();
      expect(find.textContaining('kříží'), findsOneWidget);
      final hotovo = find.widgetWithText(FilledButton, 'Hotovo');
      expect(tester.widget<FilledButton>(hotovo).onPressed, isNull);

      await klepni(tester, find.text('Zpět'));
      expect(find.text('50 ha'), findsOneWidget);
      await klepni(tester, hotovo);
      final uloz = find.widgetWithText(FilledButton, 'Uložit teritorium');
      expect(tester.widget<FilledButton>(uloz).onPressed, isNull, reason: 'není vybraný druh');
      await klepni(tester, find.text('Prase'));
      await klepni(tester, find.text('Zima'));
      await klepni(tester, uloz);

      final t = (await ulozena(tester)).single;
      expect((t.druh, t.obdobi), ('Prase divoké', ObdobiTeritoria.zima));
      expect(k.read(kresleniProvider), isNull);
      expect(k.read(nastaveniMapyProvider).ukazujeDruh('Prase divoké'), isTrue);
      await konec(tester);
    });

    testWidgets('nový obvod stávajícího teritoria nechá druh i období', (tester) async {
      final id = (await tester.runAsync(
        () => db.ulozTeritorium(teritorium('Muflon', ctverec(50.5, 14.5), obdobi: ObdobiTeritoria.rije)),
      ))!;
      final k = await nacti(tester, const Align(alignment: Alignment.bottomCenter, child: PanelKresleni()));
      final kresleni = k.read(kresleniProvider.notifier)..zacni(teritoriumId: id);
      ctverec(50.6, 14.5).forEach(kresleni.pridej);
      await tester.pump();
      await klepni(tester, find.text('Hotovo'));
      final t = (await ulozena(tester)).single;
      expect((t.druh, t.obdobi), ('Muflon', ObdobiTeritoria.rije));
      expect(t.tvar.obsahuje((lat: 50.604, lon: 14.507)), isTrue);
      expect(k.read(kresleniProvider), isNull);
      await konec(tester);
    });

    testWidgets('klepnutí do překryvu ukáže všechny druhy, smazání se ptá', (tester) async {
      await tester.runAsync(() async {
        await db.ulozTeritorium(teritorium('Srnec obecný', ctverec(50.5, 14.5)));
        await db.ulozTeritorium(teritorium('Prase divoké', ctverec(50.504, 14.5)));
        await db.ulozTeritorium(teritorium('Muflon', ctverec(50.6, 14.5)));
        await db.ulozUlovek(ulovek('Srnec obecný', lat: 50.504, lon: 14.507));
      });
      await nacti(
        tester,
        Builder(
          builder: (c) => TextButton(
            onPressed: () => ukazTeritoriaVMiste(c, (lat: 50.506, lon: 14.507)),
            child: const Text('mapa'),
          ),
        ),
      );
      await klepni(tester, find.text('mapa'));
      expect(find.text('Srnec obecný'), findsOneWidget);
      expect(find.text('Celoročně · 100 ha · uloveno 1'), findsOneWidget);
      expect(find.text('Prase divoké'), findsOneWidget);
      expect(find.text('Muflon'), findsNothing);

      await klepni(tester, find.byTooltip('Možnosti').first);
      await klepni(tester, find.text('Smazat'));
      expect(find.text('Smazat teritorium?'), findsOneWidget);
      await klepni(tester, find.widgetWithText(FilledButton, 'Smazat'));
      expect((await ulozena(tester)).map((t) => t.druh), ['Muflon', 'Srnec obecný']);
      await konec(tester);
    });

    testWidgets('filtr druhů ve Vrstvách se pamatuje', (tester) async {
      await tester.runAsync(() => db.ulozTeritorium(teritorium('Srnec obecný', ctverec(50.5, 14.5))));
      final k = await nacti(
        tester,
        Builder(
          builder: (c) => TextButton(onPressed: () => ukazVrstvy(c), child: const Text('mapa')),
        ),
      );
      await klepni(tester, find.text('mapa'));
      expect(find.byType(FilterChip), findsOneWidget);
      await klepni(tester, find.widgetWithText(FilterChip, 'Srnec'));
      expect(k.read(nastaveniMapyProvider).ukazujeDruh('Srnec obecný'), isFalse);
      expect(nastaveni.getStringList('mapa.teritoria.skryte'), ['Srnec obecný']);
      await klepni(tester, find.text('Zakreslit teritorium'));
      expect(k.read(kresleniProvider), isNotNull);
      await konec(tester);
    });
  });
}
