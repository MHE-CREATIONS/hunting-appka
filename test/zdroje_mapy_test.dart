import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/poloha.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/features/mapa/mapa_screen.dart';
import 'package:lovecka_appka/features/mapa/mapa_stav.dart';
import 'package:lovecka_appka/features/mapa/vitr_vrstva.dart';
import 'package:lovecka_appka/features/mapa/zdroje_mapy.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show MapLibreMap;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pomocne/aplikace_r7.dart' show nactiPisma;

class _Nastaveni extends NastaveniMapyController {
  _Nastaveni(this.pocatek);
  final NastaveniMapy pocatek;
  @override
  NastaveniMapy build() => pocatek;
}

class _Poloha extends StavPolohyController {
  @override
  Future<bool> pozadej() async => false;
}

/// Mapa na šířku S25.
Future<void> _ukaz(WidgetTester t, NastaveniMapy n, {Motiv motiv = Motiv.tmavy, double pismo = 1}) async {
  SharedPreferences.setMockInitialValues({'motiv': motiv.name});
  final prefs = await SharedPreferences.getInstance();
  t.view.physicalSize = const Size(1080, 2130);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        nastaveniProvider.overrideWithValue(prefs),
        stavPolohyProvider.overrideWith(_Poloha.new),
        nastaveniMapyProvider.overrideWith(() => _Nastaveni(n)),
        zarizeniProvider.overrideWith((_) => Stream.value(const <Zarizeni>[])),
        honitbyProvider.overrideWith((_) => Stream.value(const <Honitba>[])),
        teritoriaProvider.overrideWith((_) => Stream.value(const <Teritorium>[])),
        ulovkyProvider.overrideWith((_) => Stream.value(const <Ulovek>[])),
        vlastniStylProvider.overrideWith((_, _) async => '{}'),
      ],
      child: MaterialApp(
        theme: motivPro(motiv),
        builder: (c, d) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(pismo)),
          child: d!,
        ),
        home: const RepaintBoundary(child: MapaScreen()),
      ),
    ),
  );
  await t.pump();
  await t.pump();
}

void main() {
  setUpAll(nactiPisma);

  testWidgets('místo modrého „i“ knihovny je vlastní popisek autorů', (t) async {
    await _ukaz(t, const NastaveniMapy());
    expect(t.widget<MapLibreMap>(find.byType(MapLibreMap)).attributionEnabled, isFalse);
    expect(find.text(Podklad.turisticka.autori), findsOneWidget);

    // Popisek nezasahuje do nápovědy nad ním ani do tlačítka polohy.
    final popisek = t.getRect(find.byType(ZdrojeMapy));
    expect(popisek.overlaps(t.getRect(find.textContaining('Klepnutím vyberete honitbu'))), isFalse);
    expect(popisek.overlaps(t.getRect(find.byTooltip('Moje poloha'))), isFalse);
  });

  testWidgets('klepnutí ukáže úplné zdroje zapnutých vrstev', (t) async {
    await _ukaz(t, const NastaveniMapy(podklad: Podklad.ortofoto, katastr: true, hraniceHoniteb: false));
    await t.tap(find.text('© ČÚZK'));
    await t.pumpAndSettle();
    expect(find.text(Podklad.ortofoto.zdroj), findsOneWidget);
    expect(find.textContaining('Katastrální mapa ©'), findsOneWidget);
    expect(find.textContaining('Hranice honiteb ©'), findsNothing);
  });

  testWidgets('s panelem větru a velkým písmem zůstane popisek vidět', (t) async {
    await _ukaz(t, const NastaveniMapy(vitr: true), pismo: 1.5);
    final popisek = t.getRect(find.byType(ZdrojeMapy));
    expect(popisek.overlaps(t.getRect(find.byType(PanelVetru))), isFalse);
    expect(popisek.overlaps(t.getRect(find.byTooltip('Moje poloha'))), isFalse);
    expect(t.takeException(), isNull);
  });

  test('každý podklad uvádí autory dat', () {
    for (final p in Podklad.values) {
      expect(p.autori, contains(p.rastrovy ? 'ČÚZK' : 'OpenStreetMap'));
      expect(p.zdroj, contains('©'));
    }
  });
}
