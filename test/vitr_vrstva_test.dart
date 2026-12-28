import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/data/vitr/oblast.dart';
import 'package:lovecka_appka/data/vitr/proudeni.dart';
import 'package:lovecka_appka/features/mapa/mapa_stav.dart';
import 'package:lovecka_appka/features/mapa/vitr_stav.dart';
import 'package:lovecka_appka/features/mapa/vitr_vrstva.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show CameraPosition, LatLng, MapLibreMapController;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _stred = (lat: 50.497, lon: 14.54);

/// Mapa, ze které animace čte jen kameru.
class _Mapa extends Fake implements MapLibreMapController {
  @override
  CameraPosition? cameraPosition = CameraPosition(target: LatLng(_stred.lat, _stred.lon), zoom: 13.6);
  @override
  bool isCameraMoving = false;
}

class _Vitr extends VitrController {
  _Vitr(this.pocatek);
  final VitrStav pocatek;
  @override
  VitrStav build() => pocatek;
  @override
  Future<void> ukaz(Vyrez vyrez) async {}
  @override
  void vyberHodinu(int index) =>
      state = VitrStav(faze: state.faze, pole: state.pole, hodiny: state.hodiny, hodina: index, stazeno: state.stazeno);
}

class _Vyrez extends VyrezMapyController {
  @override
  Vyrez? build() => Vyrez.kolem(_stred, km: 2);
}

PoleVetru _pole(double x, double y) {
  const pocet = OblastVetru.bodu * OblastVetru.bodu;
  return PoleVetru(
    OblastVetru.pro(Vyrez.kolem(_stred, km: 2))!,
    Float32List(pocet)..fillRange(0, pocet, x),
    Float32List(pocet)..fillRange(0, pocet, y),
  );
}

List<PodminkyVetru> _hodiny() => [
  for (var i = 0; i < 48; i++)
    PodminkyVetru(
      cas: DateTime.now().toUtc().add(Duration(hours: i)),
      rychlost: List.filled(9, 3),
      smer: List.filled(9, 270),
      oblacnost: 1,
    ),
];

void main() {
  late SharedPreferences nastaveni;
  setUpAll(() => initializeDateFormatting('cs'));
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    nastaveni = await SharedPreferences.getInstance();
  });

  Widget obrazovka(VitrStav stav, {Motiv motiv = Motiv.tmavy, _Mapa? mapa}) => ProviderScope(
    overrides: [
      nastaveniProvider.overrideWithValue(nastaveni),
      vitrProvider.overrideWith(() => _Vitr(stav)),
      vyrezMapyProvider.overrideWith(_Vyrez.new),
    ],
    child: MaterialApp(
      theme: motivPro(motiv),
      home: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: AnimaceVetru(mapa: mapa ?? _Mapa())),
            const Positioned.fill(child: ZamerovacVetru()),
            const Positioned(left: 12, right: 12, bottom: 12, child: PanelVetru()),
          ],
        ),
      ),
    ),
  );

  void displejS25(WidgetTester tester, {double pismo = 1}) {
    tester.view
      ..physicalSize = const Size(1080, 2100)
      ..devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = pismo;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final pismo in [1.0, 1.3]) {
    for (final motiv in Motiv.values) {
      testWidgets('panel se vejde a řekne směr i kam jde pach (${motiv.name}, písmo $pismo)', (tester) async {
        displejS25(tester, pismo: pismo);
        await tester.pumpWidget(
          obrazovka(
            VitrStav(faze: FazeVetru.hotovo, pole: _pole(3.2, 0), hodiny: _hodiny()),
            motiv: motiv,
          ),
        );
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 40));
        }
        expect(find.text('3,2 m/s od západu'), findsOneWidget);
        expect(find.textContaining('na východ'), findsOneWidget);
        expect(find.text('Teď'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.drag(find.byType(Slider), const Offset(60, 0));
        await tester.pump();
        expect(find.text('Teď'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('stavy bez větru: načítání, oddálená mapa, bez spojení', (tester) async {
    displejS25(tester);
    for (final (faze, text) in [
      (FazeVetru.nacitaSe, 'Počítám vítr…'),
      (FazeVetru.oddaleno, 'Přibližte mapu'),
      (FazeVetru.bezSpojeni, 'Vítr se nenačetl'),
    ]) {
      await tester.pumpWidget(
        KeyedSubtree(
          key: ValueKey(faze),
          child: obrazovka(VitrStav(faze: faze)),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(text), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
    }
  });

  testWidgets('křížek vítr vypne', (tester) async {
    displejS25(tester);
    await tester.pumpWidget(obrazovka(VitrStav(faze: FazeVetru.hotovo, pole: _pole(0.1, 0), hodiny: _hodiny())));
    expect(find.text('Skoro bezvětří'), findsOneWidget);
    final kontejner = ProviderScope.containerOf(tester.element(find.byType(PanelVetru)));
    final n = kontejner.read(nastaveniMapyProvider.notifier);
    n.nastav(kontejner.read(nastaveniMapyProvider).copyWith(vitr: true));
    await tester.tap(find.byTooltip('Vypnout vítr'));
    expect(kontejner.read(nastaveniMapyProvider).vitr, isFalse);
  });
}
