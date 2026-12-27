import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/data/teritoria.dart';
import 'package:lovecka_appka/data/vyskyt.dart';
import 'package:lovecka_appka/features/mapa/mapa_stav.dart';
import 'package:lovecka_appka/features/mapa/vyskyt_vrstva.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Polygon obdelnik(double jih, double zapad, double sever, double vychod) => Polygon([
  [(lat: jih, lon: zapad), (lat: jih, lon: vychod), (lat: sever, lon: vychod), (lat: sever, lon: zapad)],
]);

Polygon bod(double lat, double lon) => Polygon([
  [(lat: lat, lon: lon)],
]);

void main() {
  final vyskyt = Vyskyt.zJson(File('assets/vyskyt/vyskyt.json').readAsStringSync());

  test('vzdálenost: překryv je 0, jinak k nejbližší straně, ne jen k rohu', () {
    final a = obdelnik(50, 14, 51, 15);
    expect(vzdalenostKm(obdelnik(50.4, 14.4, 50.6, 14.6), a), 0, reason: 'honitba celá uvnitř');
    expect(vzdalenostKm(obdelnik(49, 13, 52, 16), a), 0, reason: 'oblast celá uvnitř honitby');
    expect(vzdalenostKm(bod(50.5, 14.5), a), 0);
    expect(vzdalenostKm(bod(49.9, 14.5), a), closeTo(11.13, 0.05));
    expect(vzdalenostKm(obdelnik(49.8, 14.4, 49.9, 14.6), a), closeTo(11.13, 0.05));
  });

  test('přibalená data: známé druhy, nálezy leží v oblasti a kraje mají statistiku', () {
    expect(druhySparkate, containsAll(vyskyt.druhy.keys));
    expect(vyskyt.druhy.keys, isNot(contains(anyOf(druhyPoCeleCr))));
    for (final MapEntry(key: druh, value: v) in vyskyt.druhy.entries) {
      expect(v.nalezy.every(v.oblast.obsahuje), isTrue, reason: druh);
    }
    expect(vyskyt.kraje, hasLength(13));
    expect(vyskyt.krajV((lat: 50.0755, lon: 14.4378))!.nazev, 'Praha a Středočeský');
    expect(vyskyt.krajV((lat: 50.7671, lon: 15.0562))!.nazev, 'Liberecký');
    expect(vyskyt.krajV((lat: 49.1951, lon: 16.6068))!.nazev, 'Jihomoravský');
    // Celostátní součet lovu podle ČSÚ za 2024/2025.
    int lov(String druh) => vyskyt.kraje.fold(0, (s, k) => s + k.lov[druh]!);
    expect((lov('Jelen evropský'), lov('Daněk skvrnitý'), lov('Muflon')), (35001, 50245, 11009));
  });

  test('stav druhu podle vzdálenosti, mimo ČR žádný odhad', () {
    StavVyskytu stav(double km) => DruhVOkoli(druh: 'Muflon', kmKOblasti: km).stav;
    expect([0.0, 0.1, 10.0, 10.1].map(stav), [
      StavVyskytu.dolozeny,
      StavVyskytu.blizkoHranice,
      StavVyskytu.blizkoHranice,
      StavVyskytu.nedolozeny,
    ]);
    expect(vyskyt.vOkoli(bod(48.2, 16.4)), isEmpty);
    final okoli = vyskyt.vOkoli(bod(50.495, 14.54));
    expect(okoli, hasLength(vyskyt.druhy.length));
    expect(okoli.where((d) => d.druh == 'Sika japonský a Dybowského').single.lovNa1000Ha, isNull);
    expect(okoli.where((d) => d.druh == 'Daněk skvrnitý').single.lovNa1000Ha, closeTo(11, 0.1));
  });

  test('mapa: jen vybraný druh, díra patří k vlastnímu obvodu', () {
    expect((vyskytGeojson(vyskyt, null)['features'] as List), isEmpty);
    final data = Vyskyt(
      druhy: {
        'Muflon': OblastVyskytu(
          oblast: Polygon([
            ...obdelnik(50, 14, 51, 15).prstence,
            ...obdelnik(50.4, 16.4, 50.6, 16.6).prstence,
            ...obdelnik(50, 16, 51, 17).prstence,
          ]),
          nalezy: const [(lat: 50.1, lon: 14.1)],
        ),
      },
      kraje: const [],
    );
    final prvky = (jsonDecode(jsonEncode(vyskytGeojson(data, 'Muflon'))) as Map)['features'] as List;
    final casti = ((prvky.first as Map)['geometry'] as Map)['coordinates'] as List;
    expect(casti.map((c) => (c as List).length), [1, 2]);
  });

  testWidgets('přehled u honitby upozorní na hranici a ukáže druh na mapě', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final nastaveni = await SharedPreferences.getInstance();
    final data = Vyskyt(
      druhy: {
        'Muflon': OblastVyskytu(oblast: obdelnik(50, 14, 51, 15), nalezy: const []),
        'Daněk skvrnitý': OblastVyskytu(oblast: obdelnik(50.55, 14, 51, 15), nalezy: const []),
        'Jelen evropský': OblastVyskytu(oblast: obdelnik(49, 14, 49.5, 15), nalezy: const []),
      },
      kraje: [
        Kraj(
          nazev: 'Zkušební',
          hranice: obdelnik(48, 12, 52, 18),
          ha: 100000,
          lov: const {'Muflon': 150, 'Jelen evropský': 290},
        ),
      ],
    );
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [nastaveniProvider.overrideWithValue(nastaveni), vyskytProvider.overrideWith((ref) => data)],
        child: MaterialApp(
          theme: motivPro(Motiv.tmavy),
          home: Consumer(
            builder: (context, r, _) {
              ref = r;
              return Scaffold(
                body: TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) =>
                        SingleChildScrollView(child: ZverVOkoliSekce(tvar: obdelnik(50.45, 14.4, 50.5, 14.5))),
                  ),
                  child: const Text('honitba'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('honitba'));
    await tester.pumpAndSettle();
    expect(find.text('Srnec a Prase'), findsOneWidget);
    expect(find.text('Doložený'), findsOneWidget);
    expect(find.text('Lov v kraji 1,5\u00a0/\u00a01\u00a0000\u00a0ha'), findsOneWidget);
    expect(find.text('6 km od hranice'), findsOneWidget);
    expect(find.textContaining('Jelen 106 km, lov v kraji 2,9'), findsOneWidget);

    await tester.tap(find.text('Daněk'));
    await tester.pumpAndSettle();
    expect(find.text('Daněk'), findsNothing);
    expect(ref.read(nastaveniMapyProvider).vyskytDruhu, 'Daněk skvrnitý');
    expect(ref.read(cilMapyProvider), isNotNull);
  });
}
