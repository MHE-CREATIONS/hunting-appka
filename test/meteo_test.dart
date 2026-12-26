import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/data/meteo/meteo.dart';
import 'package:lovecka_appka/data/meteo/meteo_mista.dart';
import 'package:lovecka_appka/data/meteo/meteo_popisy.dart';
import 'package:lovecka_appka/features/dnes/meteo_bloky.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Odpověď ve tvaru Open-Meteo (timeformat=unixtime): 3 h zpět + 49 h dopředu.
String odpoved(DateTime ted) {
  final h0 = DateTime.utc(ted.year, ted.month, ted.day, ted.hour);
  final casy = [for (var i = -3; i < 49; i++) h0.add(Duration(hours: i)).millisecondsSinceEpoch ~/ 1000];
  return jsonEncode({
    'latitude': 49.8,
    'longitude': 15.48,
    'current': {
      'time': ted.millisecondsSinceEpoch ~/ 1000,
      'temperature_2m': 3.4,
      'apparent_temperature': -0.6,
      'relative_humidity_2m': 88,
      'wind_speed_10m': 3.2,
      'wind_gusts_10m': 7.9,
      'wind_direction_10m': 315,
      'pressure_msl': 1018.2,
      'precipitation': 0.0,
      'cloud_cover': 75,
      'weather_code': 3,
    },
    'hourly': {
      'time': casy,
      'temperature_2m': [for (var i = 0; i < casy.length; i++) 10.0 + i / 10],
      'wind_speed_10m': [for (var i = 0; i < casy.length; i++) 3.0],
      'wind_gusts_10m': [for (var i = 0; i < casy.length; i++) 8.0],
      'wind_direction_10m': [for (var i = 0; i < casy.length; i++) 300],
      'pressure_msl': [for (var i = 0; i < casy.length; i++) 1014.0 + i],
      'precipitation': [for (var i = 0; i < casy.length; i++) i == 5 ? 0.4 : 0.0],
      'precipitation_probability': [for (var i = 0; i < casy.length; i++) null],
      'cloud_cover': [for (var i = 0; i < casy.length; i++) 80],
      'weather_code': [for (var i = 0; i < casy.length; i++) i == 5 ? 61 : 3],
    },
  });
}

Future<void> dokonci(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('cs'));

  test('rozbor odpovědi Open-Meteo', () {
    final ted = DateTime.utc(2026, 12, 19, 18, 30);
    final p = MeteoPredpoved.zOpenMeteo(jsonDecode(odpoved(ted)) as Map<String, dynamic>, stazeno: ted, ted: ted);
    expect(p.aktualni.teplota, 3.4);
    expect(p.aktualni.smer, 315);
    expect(p.hodiny, hasLength(48));
    expect(p.hodiny.first.cas, DateTime.utc(2026, 12, 19, 18));
    expect(p.tlakPred3h, 1014.0);
    expect(p.tendenceTlaku, closeTo(4.2, 0.01));
    expect(p.hodiny.first.pravdepodobnost, isNull);
  });

  test('chyba v odpovědi', () {
    expect(
      () => MeteoPredpoved.zOpenMeteo({'error': true, 'reason': 'x'}, stazeno: DateTime.now()),
      throwsFormatException,
    );
  });

  test('adresa dotazu', () {
    final u = MeteoKlient.adresa(49.123456, 15.5);
    expect(u.host, 'api.open-meteo.com');
    expect(u.queryParameters['models'], 'dwd_icon_seamless');
    expect(u.queryParameters['wind_speed_unit'], 'ms');
    expect(u.queryParameters['latitude'], '49.123');
  });

  test('síla a směr větru slovy', () {
    expect(silaVetru(0.2), 'Bezvětří');
    expect(silaVetru(0.7), 'Vánek');
    expect(silaVetru(3.4), 'Mírný vítr');
    expect(odkudFouka(90), 'od východu');
    expect(kamNesePach(90), 'na západ');
    expect(kamNesePach(359), 'na jih');
  });

  test('světové strany', () {
    expect(svetovaStrana(0), 'S');
    expect(svetovaStrana(359), 'S');
    expect(svetovaStrana(315), 'SZ');
    expect(svetovaStrana(100), 'V');
    expect(svetovaStrana(200), 'J');
  });

  group('karta', () {
    late SharedPreferences nastaveni;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      nastaveni = await SharedPreferences.getInstance();
    });

    Widget aplikace(http.Client klient) => ProviderScope(
      overrides: [
        nastaveniProvider.overrideWithValue(nastaveni),
        meteoKlientProvider.overrideWithValue(MeteoKlient(klient: klient)),
      ],
      child: MaterialApp(
        theme: motivPro(Motiv.tmavy),
        home: const Scaffold(
          body: SingleChildScrollView(child: Column(children: [MeteoHlavicka(), MeteoHodinyBlok(), MeteoDlazdice()])),
        ),
      ),
    );

    testWidgets('ukáže teplotu a vítr a uloží předpověď', (tester) async {
      await tester.pumpWidget(aplikace(MockClient((_) async => http.Response(odpoved(DateTime.now().toUtc()), 200))));
      await dokonci(tester);
      expect(find.text('3°'), findsOneWidget);
      expect(find.text('Zataženo'), findsOneWidget);
      expect(find.textContaining('3,2 m/s', findRichText: true), findsOneWidget);
      expect(find.text('Od severozápadu'), findsOneWidget);
      expect(find.text('Pach na jihovýchod'), findsOneWidget);
      expect(find.textContaining('Aktualizováno'), findsOneWidget);
      expect(nastaveni.getString('meteo_posledni'), isNotNull);
    });

    testWidgets('velké písmo nepřeteče', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.4;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(aplikace(MockClient((_) async => http.Response(odpoved(DateTime.now().toUtc()), 200))));
      await dokonci(tester);
      expect(find.byType(HodinovyPruh), findsOneWidget);
      expect(find.text('Tlak'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bez spojení ukáže uloženou předpověď', (tester) async {
      final stazeno = DateTime.now().subtract(const Duration(hours: 2));
      await MeteoMezipamet(nastaveni).uloz(odpoved(stazeno.toUtc()), stazeno);
      await tester.pumpWidget(aplikace(MockClient((_) async => throw http.ClientException('offline'))));
      await dokonci(tester);
      expect(find.textContaining('Bez spojení'), findsOneWidget);
      expect(find.text('3°'), findsOneWidget);
    });

    testWidgets('uloženou předpověď ukáže hned a novou doplní', (tester) async {
      final stazeno = DateTime.now().subtract(const Duration(hours: 2));
      await MeteoMezipamet(nastaveni).uloz(odpoved(stazeno.toUtc()), stazeno);
      final sit = Completer<http.Response>();
      await tester.pumpWidget(aplikace(MockClient((_) => sit.future)));
      await dokonci(tester);
      expect(find.text('3°'), findsOneWidget);
      expect(find.textContaining('načítám novou'), findsOneWidget);

      sit.complete(http.Response(odpoved(DateTime.now().toUtc()), 200));
      await dokonci(tester);
      expect(find.textContaining('Aktualizováno'), findsOneWidget);
    });

    testWidgets('po přepnutí místa neukazuje počasí předchozího', (tester) async {
      final sit = Completer<http.Response>();
      var dotazu = 0;
      await tester.pumpWidget(
        aplikace(
          MockClient(
            (_) => dotazu++ == 0 ? Future.value(http.Response(odpoved(DateTime.now().toUtc()), 200)) : sit.future,
          ),
        ),
      );
      await dokonci(tester);
      expect(find.text('3°'), findsOneWidget);
      final kontejner = ProviderScope.containerOf(tester.element(find.byType(MeteoHlavicka)));
      kontejner.read(meteoMistaProvider.notifier).pridej('Posed u buku', 50.1, 14.5);
      await dokonci(tester);
      expect(dotazu, 2);
      expect(find.text('3°'), findsNothing);
      sit.complete(http.Response(odpoved(DateTime.now().toUtc()), 200));
      await dokonci(tester);
      expect(find.text('3°'), findsOneWidget);
    });

    testWidgets('uložené místo: výběr, dotaz na jeho souřadnice, trvalost a smazání', (tester) async {
      final dotazy = <Uri>[];
      final klient = MockClient((r) async {
        dotazy.add(r.url);
        return http.Response(odpoved(DateTime.now().toUtc()), 200);
      });
      await tester.pumpWidget(aplikace(klient));
      await dokonci(tester);
      expect(dotazy.last.queryParameters['latitude'], '49.800');

      final kontejner = ProviderScope.containerOf(tester.element(find.byType(MeteoHlavicka)));
      final m = kontejner.read(meteoMistaProvider.notifier).pridej('Posed u buku', 50.1234, 14.5);
      await dokonci(tester);
      expect(find.text('Posed u buku'), findsOneWidget);
      expect(dotazy.last.queryParameters['latitude'], '50.123');
      expect(nastaveni.getString('meteo_vybrane'), m.id);
      expect(nastaveni.getString('meteo_posledni_${m.id}'), isNotNull);

      expect(find.text('Moje poloha'), findsNothing);
      kontejner.read(meteoMistaProvider.notifier).vyber(null);
      await dokonci(tester);
      expect(nastaveni.getString('meteo_vybrane'), isNull);
      expect(nastaveni.getString('meteo_mista'), contains('Posed u buku'));

      kontejner.read(meteoMistaProvider.notifier).smaz(m.id);
      await dokonci(tester);
      expect(find.text('Posed u buku'), findsNothing);
      expect(nastaveni.getString('meteo_posledni_${m.id}'), isNull);
    });

    testWidgets('bez spojení a bez uložené předpovědi ukáže chybu', (tester) async {
      await tester.pumpWidget(aplikace(MockClient((_) async => http.Response('{"error":true,"reason":"x"}', 400))));
      await dokonci(tester);
      expect(find.textContaining('nepodařilo stáhnout'), findsOneWidget);
    });
  });
}
