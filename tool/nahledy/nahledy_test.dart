// Náhledy obrazovek Dnes a Doby lovu s ukázkovými daty ze zadání R7.
// Čas, počasí i poloha jsou ukázkové, sluneční časy a doby lovu jsou spočítané.
// Spuštění: flutter test tool/nahledy/nahledy_test.dart
// Výstup: build/nahledy/*.png (není v test/, aby se nespouštěl v CI)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/theme/motivy.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/pomocne/aplikace_r7.dart';

void main() {
  setUpAll(nactiPisma);

  Future<void> uloz(WidgetTester tester, String nazev) async {
    final vrstva = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final obraz = await vrstva.toImage(Offset.zero & tester.view.physicalSize);
      final data = await obraz.toByteData(format: ui.ImageByteFormat.png);
      File('build/nahledy/$nazev.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  void nahled(
    String nazev,
    String adresa, {
    double sirka = 360,
    double vyska = 780,
    double pismo = 1,
    Motiv motiv = Motiv.tmavy,
    Future<void> Function(WidgetTester)? pred,
  }) => testWidgets(nazev, (tester) async {
    debugDisableShadows = false;
    await otevri(tester, adresa, sirka: sirka, vyska: vyska, pismo: pismo, pomer: 2, motiv: motiv);
    if (pred != null) {
      await pred(tester);
      await dokonci(tester);
      await tester.pump(const Duration(seconds: 1));
    }
    await uloz(tester, nazev);
    debugDisableShadows = true;
  });

  Future<void> klepni(WidgetTester t, String text) async {
    final cil = find.text(text).last;
    await t.pump();
    await t.ensureVisible(cil);
    await t.pump();
    await t.tap(cil);
  }

  const doby = '/dnes/doby-lovu';

  nahled('01-dnes', '/dnes');
  nahled('02-pocasi', '/dnes/pocasi', vyska: 860);
  nahled('03-predpoved', '/dnes/predpoved', vyska: 860);
  nahled('04-slunce-mesic', '/dnes/slunce-mesic');
  nahled('05-prehled', doby, vyska: 1060);
  nahled('06-legenda', doby, vyska: 1000, pred: (t) => klepni(t, 'Legenda'));
  nahled('07-muflon', doby, vyska: 1000, pred: (t) => klepni(t, 'Muflon'));
  nahled('08-loncak', doby, vyska: 1160, pred: (t) => klepni(t, 'Lončák'));
  nahled('09-do-10-dnu', doby, vyska: 900, pred: (t) => klepni(t, 'Do 10 dnů'));
  nahled(
    '10-hledani-za',
    doby,
    vyska: 900,
    pred: (t) async {
      await t.tap(find.byTooltip('Hledat druh'));
      await t.pump();
      await t.enterText(find.byType(TextField), 'za');
    },
  );
  nahled(
    '11-druhy',
    doby,
    vyska: 1000,
    pred: (t) async {
      await klepni(t, 'Druhy');
      await t.pump();
      await klepni(t, 'Muflon');
      await klepni(t, 'Prase divoké');
    },
  );
  nahled('12-co-konci', doby, vyska: 960, pred: (t) => klepni(t, 'Co končí'));
  nahled('13-filtry', doby, pred: (t) => klepni(t, 'Řadit a filtrovat'));
  nahled('14-napoveda', doby, vyska: 1000, pred: (t) => t.tap(find.byTooltip('Nápověda')));
  nahled(
    '15-cele-obdobi',
    doby,
    vyska: 900,
    pred: (t) async {
      await klepni(t, 'Muflon');
      await t.pump();
      await klepni(t, 'Celé období lovu');
    },
  );
  nahled(
    '16-vsechny-skupiny',
    doby,
    vyska: 2100,
    pred: (t) async {
      for (var i = 0; i < 2; i++) {
        await t.tap(find.textContaining('Další druhy'));
        await t.pump();
      }
    },
  );
  for (final m in [Motiv.nocni, Motiv.denni]) {
    nahled('20-dnes-${m.name}', '/dnes', motiv: m);
    nahled('21-prehled-${m.name}', doby, motiv: m, vyska: 1000, pred: (t) => klepni(t, 'Muflon'));
    nahled('22-slunce-${m.name}', '/dnes/slunce-mesic', motiv: m);
  }
  for (final (s, p) in [(320.0, 1.0), (320.0, 1.3), (320.0, 1.5), (390.0, 1.3), (412.0, 1.5)]) {
    final k = '${s.round()}-${(p * 100).round()}';
    nahled('30-dnes-$k', '/dnes', sirka: s, pismo: p, vyska: 1000);
    nahled('31-prehled-$k', doby, sirka: s, pismo: p, vyska: 1700, pred: (t) => klepni(t, 'Muflon'));
    nahled('32-pocasi-$k', '/dnes/pocasi', sirka: s, pismo: p, vyska: 1150);
    nahled('33-predpoved-$k', '/dnes/predpoved', sirka: s, pismo: p, vyska: 1000);
    nahled('34-slunce-$k', '/dnes/slunce-mesic', sirka: s, pismo: p, vyska: 1000);
    nahled('35-filtr-$k', doby, sirka: s, pismo: p, vyska: 1500, pred: (t) => klepni(t, 'Do 10 dnů'));
  }
}
