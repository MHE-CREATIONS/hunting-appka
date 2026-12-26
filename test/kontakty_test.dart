import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lovecka_appka/core/formaty.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/nli/nli_klient.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/features/honitby/kontakty_screen.dart';
import 'package:lovecka_appka/features/mapa/honitba_sheet.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';

/// Odpověď WFS s vymyšlenou osobou. Čtverec 1 × 1 km začíná na [x] (EPSG:3857).
String wfs(String kod, String nazev, {double x = 1825783, String osoba = '', String tel = '', String email = ''}) =>
    jsonEncode({
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'properties': {
            'HONITBA': kod,
            'NAZEVHONITBY': nazev,
            'UZIVATELHONITBY': 'Myslivecký spolek $nazev, 1, Lhota, 11111 Lhota',
            'UZIVATEL_JMENO': osoba.split(' ').first,
            'UZIVATEL_PRIJMENI': osoba.split(' ').last,
            'UZIVATEL_TEL': tel,
            'UZIVATEL_EMAIL': email,
            'VYMERA_SA': 100,
          },
          'geometry': {
            'type': 'Polygon',
            'coordinates': [
              [
                [x, 6290737],
                [x + 1000, 6290737],
                [x + 1000, 6291737],
                [x, 6291737],
                [x, 6290737],
              ],
            ],
          },
        },
      ],
    });

/// Bod ležící uvnitř čtverce s výchozím x.
const bod = (lat: 49.097, lon: 16.406);

void main() {
  test('telefon z evidence jde vytočit', () {
    expect(telefonniCislo('601000111'), '+420601000111');
    expect(telefonniCislo('601 000 111, 602 000 222'), '+420601000111');
    expect(telefonniCislo('+420 601-000-111'), '+420601000111');
    expect(telefonniCislo('420601000111'), '+420601000111');
    expect(telefonniCislo('00421 901 000 111'), '+421901000111');
    expect(telefonniCislo('neuvedeno'), isNull);
    expect(telefonniCislo('12345'), isNull);
    expect(telefonniCislo(null), isNull);
    expect(formatTelefon('601000111'), '601 000 111');
    expect(formatTelefon('+421901000111'), '+421 901 000 111');
    expect(formatTelefon('neuvedeno'), 'neuvedeno');
  });

  test('kontaktní osoba z WFS NLI', () {
    final d = NliHonitby.parsujDetail(wfs('CZ1', 'Lhota', osoba: 'Jan Vzorový', tel: '601000111'))!;
    expect(d.kontakt!.jmeno, 'Jan Vzorový');
    expect(d.kontakt!.telefon, '601000111');
    expect(d.kontakt!.email, isNull);
    expect(NliHonitby.parsujDetail(wfs('CZ1', 'Lhota'))!.kontakt, isNull);
  });

  group('databáze', () {
    late Databaze db;
    setUp(() => db = Databaze(NativeDatabase.memory()));
    tearDown(() => db.close());

    DetailHonitby detail(String tel) => NliHonitby.parsujDetail(wfs('CZ1', 'Lhota', osoba: 'Jan Vzorový', tel: tel))!;

    test('uložení honitby uloží i kontakt, nové stažení ho nezdvojí', () async {
      await db.ulozHonitbuZNli(detail('601000111'));
      await db.ulozHonitbuZNli(detail('602000222'));
      final k = (await db.sledujKontakty().first).single;
      expect(k.telefon, '602000222');
      expect(k.organizace, 'Myslivecký spolek Lhota');
      expect(k.zNli, isTrue);
    });

    test('ručně upravený kontakt NLI nepřepíše ani nezdvojí', () async {
      await db.ulozKontaktZNli(detail('601000111'));
      final id = (await db.sledujKontakty().first).single.id;
      await db.ulozKontakt(
        const KontaktyHonitebCompanion(poznamka: Value('volat po šesté'), zNli: Value(false)),
        id: id,
      );
      await db.ulozKontaktZNli(detail('601 000 111'));
      expect((await db.sledujKontakty().first).single.poznamka, 'volat po šesté');
    });
  });

  group('obrazovky', () {
    late Databaze db;
    setUp(() => db = Databaze(NativeDatabase.memory()));
    tearDown(() => db.close());

    /// V bodě jsou podle obdélníků dvě honitby, skutečně leží v té druhé (CZ2).
    NliKlient nli({bool wfsPada = false}) => NliKlient(
      klient: MockClient((r) async {
        if (r.url.queryParameters['REQUEST'] == 'GetFeatureInfo') {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'features': [
                  for (final (kod, nazev) in [('CZ1', 'Sousední'), ('CZ2', 'Správná')])
                    {
                      'properties': {'Označení': kod, 'Název': nazev, 'Výměra (ha)': '100'},
                    },
                ],
              }),
            ),
            200,
          );
        }
        if (wfsPada) return http.Response('queue full', 500);
        final druha = r.url.query.contains('CZ2');
        return http.Response.bytes(
          utf8.encode(
            druha
                ? wfs('CZ2', 'Spravna', osoba: 'Jan Vzorový', tel: '601000111', email: 'jan@example.cz')
                : wfs('CZ1', 'Sousedni', x: 1835783, osoba: 'Petr Jiný', tel: '602000222'),
          ),
          200,
        );
      }),
    );

    Future<void> nacti(WidgetTester tester, Widget obrazovka, {NliKlient? klient}) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [databazeProvider.overrideWithValue(db), nliKlientProvider.overrideWithValue(klient ?? nli())],
            child: MaterialApp(theme: motivPro(Motiv.tmavy), home: obrazovka),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
    }

    /// Drift i HTTP klient běží mimo falešný čas testu, proto runAsync.
    Future<void> klepni(WidgetTester tester, Finder co) async {
      await tester.ensureVisible(co);
      await tester.runAsync(() async {
        await tester.tap(co);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> konec(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    }

    final mapa = Scaffold(
      body: Builder(
        builder: (c) => TextButton(onPressed: () => ukazHonitbuVBode(c, bod), child: const Text('mapa')),
      ),
    );

    testWidgets('klepnutí do mapy ukáže kontakt té honitby, ve které bod leží', (tester) async {
      await nacti(tester, mapa);
      await klepni(tester, find.text('mapa'));
      expect(find.text('Kód CZ2 · 100 ha'), findsOneWidget);
      expect(find.text('Jan Vzorový'), findsOneWidget);
      expect(find.textContaining('601 000 111'), findsOneWidget);
      expect(find.text('Petr Jiný'), findsNothing);
      expect(find.byTooltip('Zavolat'), findsOneWidget);

      await klepni(tester, find.text('Uložit do telefonu'));
      expect(find.text('Uložit do telefonu'), findsNothing);
      expect(find.text('Jan Vzorový'), findsOneWidget);
      final k = (await tester.runAsync(() => db.sledujKontakty().first))!.single;
      expect(k.honitbaNazev, 'Správná');
      await konec(tester);
    });

    testWidgets('při výpadku evidence se honitba nehádá a uložený kontakt zůstane', (tester) async {
      await tester.runAsync(
        () => db.ulozKontakt(
          KontaktyHonitebCompanion.insert(
            honitbaKod: 'CZ1',
            honitbaNazev: 'Sousední',
            role: RoleKontaktu.hospodar,
            jmeno: const Value('Eva Uložená'),
            telefon: const Value('603000333'),
          ),
        ),
      );
      await nacti(tester, mapa, klient: nli(wfsPada: true));
      await klepni(tester, find.text('mapa'));
      expect(find.textContaining('Vyberte ji podle mapy'), findsOneWidget);
      expect(find.text('Eva Uložená'), findsNothing);
      await klepni(tester, find.text('Sousední'));
      expect(find.text('Eva Uložená'), findsOneWidget);
      expect(find.text('Zkusit znovu'), findsOneWidget);
      await konec(tester);
    });

    testWidgets('ruční přidání hospodáře ohlídá číslo a objeví se v seznamu', (tester) async {
      await nacti(tester, mapa);
      await klepni(tester, find.text('mapa'));
      await klepni(tester, find.text('Přidat hospodáře'));
      await tester.enterText(find.widgetWithText(TextField, 'Jméno'), 'Eva Hospodářová');
      await tester.enterText(find.widgetWithText(TextField, 'Telefon'), '6030');
      await klepni(tester, find.text('Uložit'));
      expect(find.text('Zadejte devět číslic'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Telefon'), '603 000 333');
      await klepni(tester, find.text('Uložit'));
      await konec(tester);

      await nacti(tester, const KontaktyScreen());
      expect(find.text('SPRÁVNÁ'), findsOneWidget);
      expect(find.text('Eva Hospodářová'), findsOneWidget);
      await konec(tester);
    });
  });
}
