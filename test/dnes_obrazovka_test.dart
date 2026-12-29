// Dnes, Počasí, Předpověď a Slunce a Měsíc na šířkách a velikostech písma
// ze zadání R7 a při výpadku údajů.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/svetlo.dart';
import 'package:lovecka_appka/features/dnes/slunecni_casy.dart';
import 'package:lovecka_appka/features/dnes/vitr.dart';
import 'package:material_ui/material_ui.dart';

import 'pomocne/aplikace_r7.dart';

/// Skutečný obrys písmen, ne políčka, ve kterém text stojí.
Rect _obrysTextu(WidgetTester t, Finder f) {
  final p = t.renderObject<RenderParagraph>(find.descendant(of: f, matching: find.byType(RichText)));
  final delka = p.text.toPlainText().length;
  final boxy = p.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: delka));
  final r = boxy.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b));
  return r.shift(p.localToGlobal(Offset.zero));
}

/// Největší posun středu času proti středu popisku v bodech displeje.
double _posunCasu(WidgetTester t) {
  var nejvic = 0.0;
  final rada = find.byType(SlunecniCasyRadek);
  final casy = t.widget<SlunecniCasyRadek>(rada).svetlo.casy;
  for (final MapEntry(key: u, value: cas) in casy.entries) {
    Finder text(String s) => find.descendant(of: rada, matching: find.text(s));
    final a = _obrysTextu(t, text(hodina(cas))), b = _obrysTextu(t, text(u.nazev));
    expect(a.bottom, lessThanOrEqualTo(b.top + 6), reason: 'čas je nad popiskem');
    final posun = (a.center.dx - b.center.dx).abs() * t.view.devicePixelRatio;
    if (posun > nejvic) nejvic = posun;
  }
  return nejvic;
}

void main() {
  setUpAll(nactiPisma);

  for (final sirka in [320.0, 360.0, 390.0, 412.0]) {
    for (final pismo in [1.0, 1.3, 1.5]) {
      testWidgets('${sirka.round()} dp, písmo ${(pismo * 100).round()} %: časy nad popisky a nic nepřeteče', (t) async {
        for (final a in ['/dnes', '/dnes/slunce-mesic']) {
          await otevri(t, a, sirka: sirka, pismo: pismo, pomer: 3);
          await t.ensureVisible(find.byType(SlunecniCasyRadek));
          final posun = _posunCasu(t);
          expect(posun, lessThanOrEqualTo(1), reason: a);
          expect(t.takeException(), isNull, reason: a);
          await t.pumpWidget(const SizedBox());
        }
        for (final a in ['/dnes/pocasi', '/dnes/predpoved']) {
          await otevri(t, a, sirka: sirka, pismo: pismo);
          expect(t.takeException(), isNull, reason: a);
          await t.pumpWidget(const SizedBox());
        }
      });
    }
  }

  testWidgets('Dnes ukazuje hodnoty ze zadání', (t) async {
    await otevri(t, '/dnes');
    expect(find.text('Pondělí 28. prosince'), findsOneWidget);
    expect(find.text('Pach na severovýchod'), findsOneWidget);
    expect(find.text('Vítr z JZ · 2,8 m/s'), findsOneWidget);
    expect(find.text('Svítání za 6\u00a0h 17\u00a0min'), findsOneWidget);
    for (final c in ['7:22', '8:00', '16:06', '16:44']) {
      expect(find.text(c), findsOneWidget);
    }
    expect(t.widget<Kompas>(find.byType(Kompas)).smer, 225);
  });

  test('šipka větru od jihozápadu míří na severovýchod', () => expect(uhelPachu(225), closeTo(45, 1e-9)));

  testWidgets('bezvětří a neznámý směr nemají šipku', (t) async {
    await otevri(t, '/dnes', odpoved: () => ukazkovaPredpoved(ukazkovyCas, vitr: .2));
    expect(t.widget<Kompas>(find.byType(Kompas)).smer, isNull);
    expect(find.textContaining('Bezvětří'), findsWidgets);
    await t.pumpWidget(const SizedBox());
    await otevri(t, '/dnes', odpoved: () => ukazkovaPredpoved(ukazkovyCas, smer: null));
    expect(t.widget<Kompas>(find.byType(Kompas)).smer, isNull);
    expect(find.textContaining('NaN'), findsNothing);
  });

  testWidgets('bez signálu a bez polohy zůstanou sluneční časy a doby lovu', (t) async {
    await otevri(t, '/dnes', odpoved: () => null, poloha: null);
    expect(find.text('Údaj není dostupný'), findsOneWidget);
    expect(find.text('Poloha není dostupná'), findsOneWidget);
    expect(find.byType(SlunecniCasyRadek), findsOneWidget);
    expect(find.text('V době lovu 26 z 29'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('předpověď: stránky, čas podle Česka i přes půlnoc', (t) async {
    await otevri(t, '/dnes/predpoved', vyska: 900);
    expect(find.text('28. prosince'), findsOneWidget);
    expect(find.text('1 / 8'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await t.tap(find.byTooltip('Dalších šest hodin'));
      await t.pump();
    }
    expect(find.text('5 / 8'), findsOneWidget);
    expect(find.text('29. prosince'), findsOneWidget);
  });

  test('odpočet světla přes půlnoc a oba posuny času', () {
    Svetlo s(DateTime utc) => svetloK(utc, praha.lat, praha.lon);
    expect(s(DateTime.utc(2026, 12, 28, 20)).popis, startsWith('Zítřejší svítání za 10'));
    // Noc před změnou času: odpočet jde po skutečných hodinách, ne podle ciferníku.
    for (final vecer in [DateTime.utc(2027, 3, 27, 22), DateTime.utc(2027, 10, 30, 22)]) {
      final v = s(vecer);
      expect(v.casy[SvetelnaUdalost.svitani]!.difference(vecer), v.zbyva);
    }
    expect(hodina(DateTime.utc(2027, 3, 28, 0, 59)), '1:59');
    expect(hodina(DateTime.utc(2027, 3, 28, 1)), '3:00');
    expect(hodina(DateTime.utc(2027, 10, 31, 0, 59)), '2:59');
    expect(hodina(DateTime.utc(2027, 10, 31, 1)), '2:00');
  });
}
