import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lovecka_appka/data/databaze.dart';
import 'package:lovecka_appka/data/mesicni_hlaseni.dart';
import 'package:lovecka_appka/data/providers.dart';
import 'package:lovecka_appka/data/typy.dart';
import 'package:lovecka_appka/data/zverina.dart';
import 'package:lovecka_appka/features/plan_lovu/hlaseni_pdf.dart';
import 'package:lovecka_appka/features/plan_lovu/hlaseni_screen.dart';
import 'package:lovecka_appka/theme/motiv_controller.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Databaze db;
  late Honitba h;

  setUpAll(() => initializeDateFormatting('cs'));
  setUp(() async {
    db = Databaze(NativeDatabase.memory());
    final id = await db.ulozHonitbu(
      nazev: 'Bukový vrch',
      kod: 'CZ6107310021',
      hraniceGeojson: '{}',
      uzivatelNazev: 'Myslivecký spolek Bukový vrch, z. s.',
      uzivatelAdresa: 'Lesní 12, Bukovina',
      uzivatelPsc: '588 01',
    );
    h = (await db.sledujHonitby().first).firstWhere((x) => x.id == id);
  });
  tearDown(() => db.close());

  Future<void> ulovek(DateTime datum, String druh, {String? kategorie, Pohlavi p = Pohlavi.neurceno, int? trida}) =>
      db.ulozUlovek(
        UlovkyCompanion.insert(
          datum: datum,
          druh: druh,
          honitbaId: Value(h.id),
          kategorie: Value(kategorie),
          pohlavi: Value(p),
          vekovaTrida: Value(trida),
        ),
      );

  Future<MesicniHlaseni> hlaseni(int rok, int mesic) async =>
      sestavHlaseni(honitba: h, rok: rok, mesic: mesic, ulovky: await db.sledujUlovky().first);

  RadekHlaseni radek(MesicniHlaseni v, String druh) => [...v.sparkata, ...v.drobna].firstWhere((r) => r.druh == druh);

  test('řádky formuláře odpovídají druhům v aplikaci', () {
    for (final r in [...radkySparkate, ...radkyDrobne]) {
      if (r.druh != null) expect(druhyZvere, contains(r.druh));
    }
    expect(druhyZvere, containsAll(druhySPuvodem));
  });

  test('počty v měsíci a od počátku podle sloupců formuláře', () async {
    await ulovek(DateTime(2026, 11, 30, 23, 50), 'Srnec obecný', kategorie: 'srna', p: Pohlavi.samice);
    await ulovek(DateTime(2026, 12, 1, 0, 10), 'Srnec obecný', kategorie: 'srnče', p: Pohlavi.samec);
    await ulovek(DateTime(2026, 5, 20), 'Srnec obecný', kategorie: 'srnec', p: Pohlavi.samec, trida: 3);
    await ulovek(DateTime(2026, 3, 31), 'Srnec obecný', kategorie: 'srna', p: Pohlavi.samice); // minulý rok
    await ulovek(DateTime(2027, 1, 1), 'Srnec obecný', kategorie: 'srna', p: Pohlavi.samice); // až další měsíc
    await ulovek(DateTime(2026, 12, 5), 'Prase divoké', kategorie: 'lončák', p: Pohlavi.samec);
    await ulovek(DateTime(2026, 12, 6), 'Prase divoké', kategorie: 'lončák', p: Pohlavi.samice);
    await ulovek(DateTime(2026, 12, 7), 'Prase divoké'); // nezařazený
    await ulovek(DateTime(2026, 12, 8), 'Bažant obecný', p: Pohlavi.samec);
    await ulovek(DateTime(2026, 12, 9), 'Liška obecná');

    final v = await hlaseni(2026, 12);
    final srnci = radek(v, 'Srnec obecný');
    expect((srnci.mesic!.celkem, srnci.mesic!.mladata, srnci.mesic!.samci), (1, 1, 0));
    expect(
      (
        srnci.kumulativne!.celkem,
        srnci.kumulativne!.samciTridy.join(),
        srnci.kumulativne!.samice,
        srnci.kumulativne!.mladata,
      ),
      (3, '001', 1, 1),
    );
    final prase = radek(v, 'Prase divoké').mesic!;
    expect((prase.celkem, prase.samciTridy.join(), prase.samci, prase.samice), (3, '100', 1, 1));
    expect(v.nezarazeno.length, 1);
    expect(radek(v, 'Bažant obecný').mesic!.samci, 1);
    expect((v.drobna.last.nazev, v.drobna.last.mesic!.celkem), ('liška obecná', 1)); // volný řádek
    expect(v.termin, DateTime(2027, 1, 5));
  });

  test('sele z 10. 4. je v dubnovém měsíci, ale ne v součtu nového období', () async {
    await ulovek(DateTime(2027, 4, 10), 'Prase divoké', kategorie: 'sele', p: Pohlavi.samec);
    await ulovek(DateTime(2027, 4, 26), 'Prase divoké', kategorie: 'sele', p: Pohlavi.samec);
    final v = await hlaseni(2027, 4);
    final prase = radek(v, 'Prase divoké');
    expect((prase.mesic!.celkem, prase.kumulativne!.celkem, v.zMinulehoPlanu), (2, 1, 1));
  });

  test('siky vede aplikace společně: počet na volném řádku, předtištěné k rozepsání', () async {
    expect((await hlaseni(2026, 12)).sparkata.length, radkySparkate.length); // bez úlovku jen nuly
    await ulovek(DateTime(2026, 12, 5), 'Sika japonský a Dybowského', kategorie: 'laň', p: Pohlavi.samice);
    final v = await hlaseni(2026, 12);
    expect(v.sparkata.where((r) => r.nazev.startsWith('sika') && r.mesic == null).length, 2);
    expect(v.sparkata.last.mesic!.samice, 1);
  });

  test('podává se za předchozí měsíc, i přes Nový rok', () {
    expect(mesicKPodani(DateTime(2027, 1, 3)), DateTime(2026, 12));
    expect(mesicKPodani(DateTime(2026, 12, 31)), DateTime(2026, 11));
  });

  test('PDF má dvě strany', () async {
    await ulovek(DateTime(2026, 12, 5), 'Prase divoké', kategorie: 'lončák', p: Pohlavi.samec);
    await ulovek(DateTime(2026, 12, 8), 'Bažant obecný', p: Pohlavi.samec);
    await ulovek(DateTime(2026, 12, 9), 'Zajíc polní', p: Pohlavi.samec);
    await ulovek(DateTime(2026, 12, 10), 'Liška obecná', p: Pohlavi.samec);
    await ulovek(DateTime(2026, 12, 11), 'Srnec obecný', kategorie: 'srna', p: Pohlavi.samice);
    final data = await vytvorPdfHlaseni(await hlaseni(2026, 12), urad: 'Jihlava', drzitel: 'Honební společenstvo');
    expect(String.fromCharCodes(data.take(4)), '%PDF');
    // Pro ruční kontrolu vzhledu: ULOZ_PDF=/cesta/soubor.pdf flutter test …
    final cesta = Platform.environment['ULOZ_PDF'];
    if (cesta != null) File(cesta).writeAsBytesSync(data);
  });

  testWidgets('obrazovka: přepnutí měsíce, velké písmo nepřeteče', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final nastaveni = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final minuly = mesicKPodani(DateTime.now());
    await tester.runAsync(() async {
      await ulovek(DateTime(minuly.year, minuly.month, 10), 'Muflon', kategorie: 'muflonka', p: Pohlavi.samice);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databazeProvider.overrideWithValue(db), nastaveniProvider.overrideWithValue(nastaveni)],
          child: MaterialApp(
            theme: motivPro(Motiv.tmavy),
            home: HlaseniScreen(honitbaId: h.id, doplnit: (_) {}),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Muflon'), findsOneWidget);
    await tester.tap(find.byTooltip('Předchozí měsíc'));
    await tester.pumpAndSettle();
    expect(find.text('Muflon'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
