import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/core/poloha.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/plan_lovu.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/data/zverina.dart';
import 'package:lovecka_appka/features/ulovky/ulovek_formular.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('cs'));

  List<String> popisky(String druh, Pohlavi? p) => vekoveKategorie(druh, p).map((v) => v.popisek).toList();

  test('věkové kategorie se liší podle pohlaví', () {
    expect(popisky('Srnec obecný', Pohlavi.samec), ['srnče', 'I. třída', 'II. třída', 'III. třída']);
    expect(popisky('Srnec obecný', Pohlavi.samice), ['srnče', 'dospělá']);
    expect(popisky('Prase divoké', Pohlavi.samec), ['sele', 'I. třída', 'II. třída', 'III. třída']);
    expect(popisky('Prase divoké', Pohlavi.samice), ['sele', 'lončák', 'dospělá']);
    expect(popisky('Koza bezoárová', Pohlavi.samec), ['kůzle', 'dospělý']);
    expect(popisky('Bažant obecný', Pohlavi.samec), isEmpty);
    expect(popisky('Liška obecná', Pohlavi.samec), isEmpty);
    expect(popisky('Srnec obecný', null), isEmpty);
  });

  test('každá volba věku u spárkaté zvěře patří do řádku plánu', () async {
    final db = Databaze(NativeDatabase.memory());
    for (final druh in druhyZvere.where(jeSparkata)) {
      for (final p in [Pohlavi.samec, Pohlavi.samice]) {
        for (final v in vekoveKategorie(druh, p)) {
          final id = await db.ulozUlovek(
            UlovkyCompanion.insert(
              datum: DateTime(2026, 9, 1),
              druh: druh,
              kategorie: Value(v.kategorie),
              pohlavi: Value(p),
              vekovaTrida: Value(v.trida),
            ),
          );
          final u = (await db.sledujUlovek(id).first)!;
          expect(polozkyPlanu(druh).map((x) => x.klic), contains(klicKusu(u)), reason: '$druh ${v.popisek}');
          expect(vekUlovku(u, p)?.popisek, v.popisek);
        }
      }
    }
    await db.close();
  });

  group('formulář', () {
    late Databaze db;
    setUp(() => db = Databaze(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<void> otevri(WidgetTester tester, {Ulovek? ulovek}) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: '/f',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const SizedBox(),
            routes: [
              GoRoute(
                path: 'f',
                builder: (_, _) => UlovekFormular(ulovek: ulovek),
              ),
              GoRoute(path: 'denik/ulovek/:id', builder: (_, _) => const Text('uloženo')),
            ],
          ),
        ],
      );
      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [databazeProvider.overrideWithValue(db), posledniPolohaProvider.overrideWith((_) async => null)],
            child: MaterialApp.router(theme: motivPro(Motiv.tmavy), routerConfig: router),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
    }

    Future<void> uloz(WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.tap(find.text('Uložit'));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
    }

    Future<List<Ulovek>> ulozene(WidgetTester tester) async =>
        (await tester.runAsync(() => db.select(db.ulovky).get()))!;

    Future<void> konec(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('bez druhu, pohlaví a věku nejde uložit', (tester) async {
      await otevri(tester);
      await uloz(tester);
      expect(find.text('Vyberte druh'), findsOneWidget);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prase divoké').last);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.question_mark), findsNothing); // u spárkaté pohlaví nejde vynechat
      await uloz(tester);
      expect(find.text('Vyberte pohlaví'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.female));
      await tester.pumpAndSettle();
      await uloz(tester);
      expect(find.text('Vyberte věkovou kategorii'), findsOneWidget);
      expect(await ulozene(tester), isEmpty);
      await tester.tap(find.textContaining('lončák'));
      await tester.pumpAndSettle();
      await uloz(tester);
      final u = (await ulozene(tester)).single;
      expect((u.druh, u.pohlavi, u.kategorie), ('Prase divoké', Pohlavi.samice, 'lončák'));
      await konec(tester);
    });

    testWidgets('dřívější záznam s ruční kategorií: doplní se a text zůstane v poznámce', (tester) async {
      final u = (await tester.runAsync(() async {
        final id = await db.ulozUlovek(
          UlovkyCompanion.insert(
            datum: DateTime(2026, 9, 1),
            druh: 'Jelen evropský',
            kategorie: const Value('špičák'),
            pohlavi: const Value(Pohlavi.samec),
          ),
        );
        return db.sledujUlovek(id).first;
      }))!;
      await otevri(tester, ulovek: u);
      await tester.tap(find.textContaining('I. třída · 1–4 roky'));
      await tester.pumpAndSettle();
      await uloz(tester);
      final po = (await ulozene(tester)).single;
      expect((po.kategorie, po.vekovaTrida, po.poznamka), ('jelen', 1, 'Kategorie: špičák'));
      await konec(tester);
    });
  });
}
