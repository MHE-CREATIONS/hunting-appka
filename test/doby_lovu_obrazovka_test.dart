// Doby lovu na obrazovce: šířky a velikosti písma ze zadání R7, záhlaví
// skupin, blok prasete, legenda, filtry a zachování výběru.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/data/kalendar_lovu.dart';
import 'package:lovecka_appka/features/doby_lovu/doby_lovu_screen.dart';
import 'package:lovecka_appka/features/doby_lovu/prehled.dart';
import 'package:lovecka_appka/features/doby_lovu/znacky.dart';
import 'package:lovecka_appka/widgets/obrazovka.dart';
import 'package:material_ui/material_ui.dart';

import 'pomocne/aplikace_r7.dart';

const _doby = '/dnes/doby-lovu';

Future<void> _klepni(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await dokonci(t);
}

Finder _popis(String zacatek) => find.byWidgetPredicate((w) => w is Dotyk && (w.popis?.startsWith(zacatek) ?? false));
Finder _uvnitr(Finder predek, Finder co) => find.descendant(of: predek, matching: co);

Future<void> _ukazVse(WidgetTester t) async {
  while (find.textContaining('Další druhy').evaluate().isNotEmpty) {
    await _klepni(t, find.textContaining('Další druhy'));
  }
}

Future<void> _hledej(WidgetTester t, String dotaz) async {
  await _klepni(t, find.byTooltip('Hledat druh'));
  await t.enterText(find.byType(TextField), dotaz);
  await dokonci(t);
}

void main() {
  setUpAll(nactiPisma);

  for (final sirka in [320.0, 360.0, 390.0, 412.0]) {
    for (final pismo in [1.0, 1.3, 1.5]) {
      group('${sirka.round()} dp, písmo ${(pismo * 100).round()} %:', () {
        testWidgets('přehled nepřeteče, záhlaví jsou stejná, plochy mají 48 dp', (t) async {
          await otevri(t, _doby, sirka: sirka, pismo: pismo, vyska: 900);
          await _ukazVse(t);
          expect(find.text('29 z 29 druhů'), findsOneWidget);

          final zahlavi = find.byType(ZahlaviSkupiny);
          expect(t.widgetList<ZahlaviSkupiny>(zahlavi).map((z) => z.nazev), [
            'Spárkatá zvěř',
            'Prase divoké',
            'Srstnatá zvěř',
            'Pernatá zvěř',
          ]);
          final vysky = <double>{}, leve = <double>{}, styly = <TextStyle?>{};
          for (final z in t.widgetList<ZahlaviSkupiny>(zahlavi)) {
            final f = find.byWidget(z);
            final nazev = _uvnitr(f, find.text(z.nazev));
            final obrys = t.getRect(f);
            vysky.add(obrys.height);
            leve.add(t.getRect(nazev).left - obrys.left);
            styly.add(t.widget<Text>(nazev).style);
            // Nic v záhlaví nesmí přečnívat ani se dotýkat okraje.
            for (final e in _uvnitr(f, find.byType(Text)).evaluate()) {
              final r = t.getRect(find.byWidget(e.widget));
              expect(r.top, greaterThan(obrys.top));
              expect(r.bottom, lessThan(obrys.bottom));
            }
          }
          expect(vysky, {pismo == 1 ? 56.0 : 50 * pismo});
          expect(leve, {12.0});
          expect(styly, hasLength(1));

          for (final e in find.byType(Dotyk).evaluate()) {
            expect(e.size!.height, greaterThanOrEqualTo(48));
            expect(e.size!.width, greaterThanOrEqualTo(48));
          }
          expect(t.takeException(), isNull);

          // Poslední řádek jde vyrolovat nad spodní lištu.
          final konec = find.text('ČR · běžná honitba bez obory a bažantnice');
          await t.ensureVisible(konec);
          await t.pump();
          expect(t.getRect(konec).bottom, lessThanOrEqualTo(t.getRect(find.byType(NavigationBar)).top));
        });

        testWidgets('značky stojí pod středem popisku, prase je v mřížce', (t) async {
          await otevri(t, _doby, sirka: sirka, pismo: pismo, vyska: 900);
          final sparkata = find.byType(ZahlaviSkupiny).first;
          final samec = _uvnitr(sparkata, find.text('Samec'));
          if (samec.evaluate().isNotEmpty) {
            expect(t.getCenter(_popis('Muflon, dospělý samec')).dx, closeTo(t.getCenter(samec).dx, 1));
          } else {
            // Bez sloupců nese popisek každá značka.
            expect(_uvnitr(_popis('Muflon, dospělý samec'), find.text('Samec')), findsOneWidget);
          }

          final bunky = [
            for (final n in ['kňour', 'bachyně', 'sele', 'lončák']) t.getRect(_popis('Prase divoké, $n')),
          ];
          for (final (i, n) in ['Kňour', 'Bachyně', 'Sele', 'Lončák'].indexed) {
            expect(t.getCenter(find.text(n)).dx, closeTo(bunky[i].center.dx, 1));
          }
          final rady = bunky.map((b) => b.top).toSet().length;
          expect(rady, anyOf(1, 2));
          if (pismo == 1) expect(rady, 1);
          expect(bunky.map((b) => b.width.round()).toSet().length, lessThanOrEqualTo(2));
        });

        testWidgets('detail, legenda, filtry, druhy, co končí a nápověda nepřetečou', (t) async {
          await otevri(t, _doby, sirka: sirka, pismo: pismo, vyska: 700);
          await _klepni(t, find.text('Legenda'));
          await _klepni(t, find.text('Legenda'));
          await _klepni(t, _popis('Muflon, všechny'));
          await _klepni(t, find.text('Celé období lovu'));
          await _klepni(t, find.byTooltip('Zavřít'));
          await _klepni(t, find.byTooltip('Nápověda'));
          await _klepni(t, find.byTooltip('Zavřít'));
          await _klepni(t, find.text('Do 10 dnů'));
          await _klepni(t, _popis('Krocan divoký, krocan'));
          await _klepni(t, find.text('Řadit a filtrovat'));
          await _klepni(t, find.text('Zobrazit výsledky'));
          await _klepni(t, find.text('Co končí'));
          await _klepni(t, find.text('Druhy'));
          await _klepni(t, find.text('Krocan divoký'));
          expect(t.takeException(), isNull);
        });
      });
    }
  }

  testWidgets('legenda a nápověda mají stejných pět vysvětlení', (t) async {
    await otevri(t, _doby, vyska: 1600);
    List<String> texty() => [
      for (final w in t.widgetList<Text>(_uvnitr(find.byType(Legenda).last, find.byType(Text))))
        w.data ?? w.textSpan!.toPlainText(),
    ];
    await _klepni(t, find.text('Legenda'));
    final rozbalena = texty();
    expect(rozbalena.where((x) => x != '!' && x != '?').toList(), hasLength(11));
    await _klepni(t, find.byTooltip('Nápověda'));
    expect(find.byType(Legenda), findsNWidgets(2));
    expect(texty(), rozbalena);
  });

  testWidgets('28. 12. 2026: počty podle filtrů a zrušení filtrů', (t) async {
    await otevri(t, _doby, vyska: 1600);
    await _klepni(t, find.text('Do 10 dnů'));
    expect(find.text('9 z 29 druhů'), findsOneWidget);
    await _klepni(t, find.text('V době'));
    expect(find.text('26 z 29 druhů'), findsOneWidget);
    await _klepni(t, find.text('Vše'));
    await _hledej(t, 'xyz');
    expect(find.text('Nic neodpovídá výběru'), findsOneWidget);
    await _klepni(t, find.text('Zrušit filtry'));
    expect(find.text('29 z 29 druhů'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('návrat z detailu zachová hledání, filtr i otevřenou kategorii', (t) async {
    await otevri(t, _doby, vyska: 900);
    await _hledej(t, 'muflon');
    await _klepni(t, find.text('Do 10 dnů'));
    final samice = _popis('Muflon, dospělá samice');
    await _klepni(t, samice);
    await _klepni(t, find.text('Celé období lovu'));
    await _klepni(t, find.byTooltip('Zavřít'));
    void beze() {
      expect(t.widget<TextField>(find.byType(TextField)).controller!.text, 'muflon');
      expect(find.text('1 z 29 druhů'), findsOneWidget);
      expect(t.widget<Dotyk>(samice).otevreno, isTrue);
    }

    beze();
    await _klepni(t, find.text('Co končí'));
    await _klepni(t, find.text('Přehled'));
    beze();
    // Přepnutí na jinou záložku aplikace a zpět.
    await _klepni(t, find.text('Více'));
    await _klepni(t, find.text('Dnes').last);
    beze();
    // Drift zavírá dotazy až po zmizení obrazovky.
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('lončák: klepnutí na značku ukáže jen jej, na název všechny čtyři', (t) async {
    await otevri(t, _doby, vyska: 1600);
    await _klepni(t, _popis('Prase divoké, lončák'));
    expect(find.text('2. rok'), findsOneWidget);
    expect(find.text('1. rok'), findsNothing);
    expect(find.text('Druhý rok života, obě pohlaví.'), findsOneWidget);
    await _klepni(t, _popis('Prase divoké, všechny'));
    expect(find.text('1. rok'), findsOneWidget);
    expect(find.text('2. rok'), findsOneWidget);
    expect(find.text('Celoročně'), findsNWidgets(4));
  });

  testWidgets('filtr Do 2 let má dva sloupce prasete, Lončák jeden', (t) async {
    await otevri(t, _doby, vyska: 1600);
    Future<void> kategorie(String nazev) async {
      await _klepni(t, find.text('Řadit a filtrovat'));
      await t.tap(find.byWidgetPredicate((w) => w is DropdownButton<FiltrKategorie>));
      await dokonci(t);
      await t.tap(find.text(nazev).last);
      await dokonci(t);
      await _klepni(t, find.text('Zobrazit výsledky'));
    }

    await kategorie('Zvěř do 2 let');
    expect(_popis('Prase divoké, sele'), findsOneWidget);
    expect(_popis('Prase divoké, lončák'), findsOneWidget);
    expect(_popis('Prase divoké, kňour'), findsNothing);
    await kategorie('Lončák');
    expect(find.textContaining('1 z 29 druhů'), findsOneWidget);
    expect(_popis('Prase divoké, lončák'), findsOneWidget);
    expect(_popis('Prase divoké, sele'), findsNothing);
  });

  testWidgets('chybějící údaj pro lončáka: tři zelené a jeden otazník', (t) async {
    final druhy = [
      for (final d in druhyLovu)
        if (!d.jePrase)
          d
        else
          DruhLovu(
            klic: d.klic,
            nazev: d.nazev,
            skupina: d.skupina,
            kategorie: [
              for (final k in d.kategorie)
                k.typ == TypKategorie.loncak ? const KategorieDruhu(TypKategorie.loncak, 'Lončák', []) : k,
            ],
          ),
    ];
    await otevri(t, _doby, vyska: 1600, obrazovka: DobyLovuScreen(druhy: druhy));
    final stavy = [
      for (final n in ['kňour', 'bachyně', 'sele', 'lončák'])
        t.widget<Znacka>(_uvnitr(_popis('Prase divoké, $n'), find.byType(Znacka))).stav,
    ];
    expect(stavy, [StavLovu.vDobe, StavLovu.vDobe, StavLovu.vDobe, StavLovu.neznamy]);
    await _klepni(t, _popis('Prase divoké, lončák'));
    expect(find.text('Termín nelze ověřit'), findsOneWidget);
  });

  testWidgets('muflonka: 31. 12. končí dnes, 1. 1. mimo dobu, 15. a 31. ledna spolu', (t) async {
    final hodiny = Hodiny(DateTime.utc(2026, 12, 31, 22, 59, 50));
    await otevri(t, _doby, vyska: 1600, hodiny: hodiny);
    await _klepni(t, _popis('Muflon, dospělá samice'));
    expect(find.text('Končí dnes'), findsOneWidget);

    // Půlnoc na otevřené obrazovce.
    hodiny.ted = DateTime.utc(2026, 12, 31, 23, 0, 5);
    await t.pump(const Duration(seconds: 21));
    await dokonci(t);
    expect(find.text('1. 1. 2027'), findsOneWidget);
    expect(find.text('Mimo dobu lovu'), findsOneWidget);
    expect(find.text('Od 1. 7.'), findsOneWidget);

    await _klepni(t, find.text('Co končí'));
    expect(find.text('Husa polní'), findsOneWidget);
    await _klepni(t, find.text('31. ledna'));
    for (final d in ['Husa běločelá', 'Husa polní', 'Husa velká', 'Jelen evropský', 'Bažant obecný']) {
      expect(find.text(d), findsOneWidget);
    }
  });

  testWidgets('vybraný den nezmění počasí a jde vrátit na dnešek', (t) async {
    await otevri(t, _doby, vyska: 900);
    await _klepni(t, _popis('Změnit datum'));
    await t.tap(find.text('31'));
    await t.pump();
    await t.tap(find.text('OK'));
    await dokonci(t);
    expect(find.text('31. 12. 2026'), findsOneWidget);
    expect(find.text('Vybraný den'), findsOneWidget);
    await _klepni(t, find.byType(Zpet));
    expect(find.text('Pondělí 28. prosince'), findsOneWidget);
    expect(find.text('V době lovu 26 z 29'), findsOneWidget);
    expect(find.text('4 °C'), findsOneWidget);
  });

  testWidgets('čtečka řekne druh, kategorii i termín jednou větou', (t) async {
    final uchyt = t.ensureSemantics();
    await otevri(t, _doby, vyska: 1600);
    final uzel = t.getSemantics(_popis('Muflon, dospělá samice'));
    expect(uzel.label, 'Muflon, dospělá samice, v době lovu, končí 31. prosince');
    expect(uzel.flagsCollection.isButton, isTrue);
    expect(uzel.flagsCollection.isExpanded, Tristate.isFalse);
    uchyt.dispose();
  });
}
