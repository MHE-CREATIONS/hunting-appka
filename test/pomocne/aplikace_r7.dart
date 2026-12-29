/// Společné prostředí pro testy a náhledy obrazovek Dnes a Doby lovu:
/// skutečná písma, pevný čas, ukázková předpověď a celá navigace.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/app/router.dart';
import 'package:lovecka_appka/core/cas.dart';
import 'package:lovecka_appka/core/poloha.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/meteo/meteo.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 28. 12. 2026 v 1:05 českého času, okamžik ze zadání R7.
final ukazkovyCas = DateTime.utc(2026, 12, 28, 0, 5);

const Souradnice praha = (lat: 50.0755, lon: 14.4378);

/// Bez skutečných písem by testy měřily čtverečky místo písmen.
Future<void> nactiPisma() async {
  await initializeDateFormatting('cs');
  Future<void> pismo(String rodina, List<String> soubory) async {
    final l = FontLoader(rodina);
    for (final s in soubory) {
      l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$s').readAsBytesSync())));
    }
    await l.load();
  }

  await pismo('NotoSans', ['NotoSans-Regular.ttf', 'NotoSans-Medium.ttf', 'NotoSans-Bold.ttf']);
  await pismo('NotoSerifDisplay', ['NotoSerifDisplay-Regular.ttf']);
  await pismo('Lucide', ['Lucide.ttf']);
  // Ikony Materialu jsou součástí Flutteru, ne repozitáře.
  final material = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (material.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(material.readAsBytesSync())))).load();
  }
}

/// Odpověď ve tvaru Open-Meteo s hodnotami z návrhu R7.
String ukazkovaPredpoved(DateTime ted, {double vitr = 2.8, double? smer = 225}) {
  const teploty = [
    4, 4, 4, 4, 4, 4, 5, 5, 5, 6, 7, 8, 9, 9, 8, 7, 6, 6, 6, 5, 5, 5, 4, 4, //
    4, 3, 3, 3, 3, 3, 4, 4, 4, 5, 5, 6, 7, 7, 6, 5, 5, 5, 4, 4, 4, 3, 3, 3,
  ];
  const srazky = {5: .2, 6: .4, 7: .2, 32: .3, 33: .2, 34: .5};
  final h0 = DateTime.utc(ted.year, ted.month, ted.day, ted.hour);
  List<Object?> rada(Object? Function(int i) f) => [for (var i = -3; i < 49; i++) f(i)];
  return jsonEncode({
    'latitude': 49.8,
    'longitude': 15.47,
    'current': {
      'time': ted.millisecondsSinceEpoch ~/ 1000,
      'temperature_2m': 4,
      'apparent_temperature': 1,
      'relative_humidity_2m': 85,
      'wind_speed_10m': vitr,
      'wind_gusts_10m': vitr * 2,
      'wind_direction_10m': smer,
      'pressure_msl': 1019,
      'precipitation': 0,
      'cloud_cover': 100,
      'weather_code': 3,
    },
    'hourly': {
      'time': rada((i) => h0.add(Duration(hours: i)).millisecondsSinceEpoch ~/ 1000),
      'temperature_2m': rada((i) => teploty[i.clamp(0, 47)]),
      'wind_speed_10m': rada((i) => i <= 0 ? vitr : 2.6 + (i % 6) * .3),
      'wind_gusts_10m': rada((_) => 5.6),
      'wind_direction_10m': rada((i) => i <= 0 ? smer : 225 + (i ~/ 6) * 45),
      'pressure_msl': rada((i) => 1019 - i * .8),
      'precipitation': rada((i) => srazky[i] ?? 0),
      'precipitation_probability': rada((_) => null),
      'cloud_cover': rada((_) => 100),
      'weather_code': rada((i) => srazky.containsKey(i) ? 61 : (i > 9 && i < 15 ? 2 : 3)),
    },
  });
}

/// Hodiny, které jde v testu posunout.
class Hodiny {
  Hodiny([DateTime? ted]) : ted = ted ?? ukazkovyCas;
  DateTime ted;
}

/// Otevře celou aplikaci na [adresa], nebo jen samotnou [obrazovka]. [odpoved] null = výpadek sítě.
Future<void> otevri(
  WidgetTester tester,
  String adresa, {
  double sirka = 360,
  double vyska = 780,
  double pismo = 1,
  double pomer = 1,
  Motiv motiv = Motiv.tmavy,
  Hodiny? hodiny,
  String? Function()? odpoved,
  Souradnice? poloha = praha,
  Map<String, Object> nastaveni = const {},
  Widget? obrazovka,
}) async {
  tester.view
    ..devicePixelRatio = pomer
    ..physicalSize = Size(sirka * pomer, vyska * pomer);
  tester.platformDispatcher.textScaleFactorTestValue = pismo;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  // Prázdná databáze v paměti pro ostatní záložky, zanikne s testem.
  final db = Databaze(NativeDatabase.memory());
  final h = hodiny ?? Hodiny();
  SharedPreferences.setMockInitialValues({'motiv': motiv.name, ...nastaveni});
  final ulozene = await SharedPreferences.getInstance();
  final telo = odpoved ?? () => ukazkovaPredpoved(h.ted.toUtc());
  final router = vytvorRouter(vychozi: adresa);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        nastaveniProvider.overrideWithValue(ulozene),
        databazeProvider.overrideWithValue(db),
        hodinyProvider.overrideWithValue(() => h.ted),
        posledniPolohaProvider.overrideWith((ref) async => poloha),
        meteoKlientProvider.overrideWithValue(
          MeteoKlient(
            klient: MockClient((_) async {
              final t = telo();
              return t == null ? throw http.ClientException('offline') : http.Response(t, 200);
            }),
          ),
        ),
      ],
      child: obrazovka != null
          ? MaterialApp(
              theme: motivPro(motiv),
              home: obrazovka,
              locale: const Locale('cs'),
              supportedLocales: const [Locale('cs')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
            )
          : MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: motivPro(motiv),
              routerConfig: router,
              locale: const Locale('cs'),
              supportedLocales: const [Locale('cs')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
            ),
    ),
  );
  await dokonci(tester);
}

/// Počká na předpověď (skutečný čas) a na doběhnutí animací.
Future<void> dokonci(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
