import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/cas.dart';
import 'package:lovecka_appka/data/doby_lovu.dart';
import 'package:lovecka_appka/data/kalendar_lovu.dart';

final _prosinec28 = DateTime(2026, 12, 28);

DruhLovu _druh(String klic) => druhyLovu.firstWhere((d) => d.klic == klic);
StavKategorie _stav(String klic, TypKategorie typ, DateTime den) =>
    stavKategorie(_druh(klic).kategorie.firstWhere((k) => k.typ == typ), den);
List<String> _vyber(VyberDruhu v, [DateTime? den]) => [for (final r in vyberDruhy(den ?? _prosinec28, v)) r.druh.nazev];

void main() {
  test('29 druhů, každý má svá pravidla a žádné pravidlo nezůstalo stranou', () {
    expect(druhyLovu, hasLength(29));
    expect({for (final d in druhyLovu) d.klic}, hasLength(29));
    for (final d in druhyLovu) {
      for (final k in d.kategorie) {
        expect(k.pravidla.isNotEmpty || k.bezDobyLovu, isTrue, reason: '${d.nazev}, ${k.nazev}');
      }
    }
    final pouzita = {for (final d in druhyLovu) ...d.kategorie.expand((k) => k.pravidla)};
    expect(dobyLovu.where((p) => !pouzita.contains(p)).map((p) => p.nazev), isEmpty);
  });

  test('28. 12. 2026: 26 z 29 v době, 9 do 10 dnů', () {
    expect(druhuVDobe(_prosinec28), 26);
    expect(_vyber(const VyberDruhu()), hasLength(29));
    expect(_vyber(const VyberDruhu(stav: FiltrStavu.vDobe)), hasLength(26));
    expect(_vyber(const VyberDruhu(stav: FiltrStavu.konci)), [
      'Muflon',
      'Srnec obecný',
      'Jelenec běloocasý',
      'Kamzík horský',
      'Koza bezoárová',
      'Zajíc polní',
      'Králík divoký',
      'Perlička obecná',
      'Krocan divoký',
    ]);
  });

  test('kategorie i stav musí splnit tatáž kategorie', () {
    const v = VyberDruhu(
      skupina: SkupinaZvere.sparkata,
      kategorie: FiltrKategorie.samice,
      stav: FiltrStavu.konci,
      razeni: RazeniDruhu.konec,
    );
    expect(_vyber(v), ['Jelenec běloocasý', 'Kamzík horský', 'Koza bezoárová', 'Muflon', 'Srnec obecný']);
    expect(_vyber(v.zmen(kategorie: FiltrKategorie.samci)), isNot(contains('Muflon')));
  });

  test('muflonka kolem konce roku, ostatní kategorie se nemění', () {
    StavKategorie s(int r, int m, int d) => _stav('muflon', TypKategorie.samice, DateTime(r, m, d));
    expect(s(2026, 12, 20).stav, StavLovu.vDobe);
    expect(s(2026, 12, 21).stav, StavLovu.konci);
    expect(s(2026, 12, 21).zbyva, 10);
    expect(s(2026, 12, 31).zbyva, 0);
    expect(s(2027, 1, 1).stav, StavLovu.mimo);
    expect(s(2027, 1, 1).zacatek, DateTime(2027, 7, 1));
    for (final d in [DateTime(2026, 12, 20), DateTime(2026, 12, 31), DateTime(2027, 1, 1)]) {
      expect(_stav('muflon', TypKategorie.samec, d).stav, StavLovu.vDobe);
      expect(_stav('muflon', TypKategorie.do2let, d).celorocne, isTrue);
    }
  });

  test('prase: do 2 let dvě kategorie, lončák jedna, přes Silvestra beze změny', () {
    List<TypKategorie> typy(FiltrKategorie f) => [
      for (final s in vyberDruhy(_prosinec28, VyberDruhu(kategorie: f)).firstWhere((r) => r.druh.jePrase).vyhovuje)
        s.typ,
    ];
    expect(typy(FiltrKategorie.do2let), [TypKategorie.sele, TypKategorie.loncak]);
    expect(typy(FiltrKategorie.loncak), [TypKategorie.loncak]);
    expect(_vyber(const VyberDruhu(kategorie: FiltrKategorie.loncak)), ['Prase divoké']);
    expect(_vyber(const VyberDruhu(skupina: SkupinaZvere.sparkata, kategorie: FiltrKategorie.do2let)), hasLength(10));
    for (final den in [DateTime(2026, 12, 31), DateTime(2027, 1, 1)]) {
      expect(_druh('prase').kategorie.every((k) => stavKategorie(k, den).celorocne), isTrue);
      expect(
        coKonci(den).expand((k) => k.skupiny.values.expand((s) => s)).map((x) => x.nazev),
        isNot(contains('Prase divoké')),
      );
    }
  });

  test('chybějící údaj změní jen svou kategorii', () {
    final prase = _druh('prase');
    final bez = DruhLovu(
      klic: 'prase',
      nazev: prase.nazev,
      skupina: prase.skupina,
      kategorie: [
        for (final k in prase.kategorie)
          k.typ == TypKategorie.loncak ? const KategorieDruhu(TypKategorie.loncak, 'Lončák', []) : k,
      ],
    );
    expect(
      [for (final k in bez.kategorie) stavKategorie(k, _prosinec28).stav],
      [StavLovu.vDobe, StavLovu.vDobe, StavLovu.vDobe, StavLovu.neznamy],
    );
    expect(druhuVDobe(_prosinec28, druhy: [bez]), 1);
  });

  test('co končí k 1. 1. 2027', () {
    final konce = coKonci(DateTime(2027));
    expect(konce.take(2).map((k) => (k.datum, k.druhu)), [(DateTime(2027, 1, 15), 3), (DateTime(2027, 1, 31), 5)]);
    expect(konce[1].skupiny.keys, [RozsahKonce.dospeli, RozsahKonce.kohout]);
    expect(konce[1].zbyva, 30);
    // Každý druh je pod jedním datem jednou.
    for (final k in konce) {
      final druhy = [for (final s in k.skupiny.values) ...s.map((x) => x.druh.klic)];
      expect(druhy.toSet(), hasLength(druhy.length));
    }
  });

  test('co končí k 28. 12. 2026: názvy podle dotčené kategorie', () {
    final prvni = coKonci(_prosinec28).first;
    expect(prvni.datum, DateTime(2026, 12, 31));
    expect(prvni.skupiny[RozsahKonce.samice]!.map((x) => x.nazev), ['Muflonka', 'Srna']);
    expect(prvni.skupiny[RozsahKonce.krocanKruta]!.map((x) => x.nazev), ['Krocan divoký']);
  });

  test('jelen 1. 2. 2027: jen do 2 let', () {
    final den = DateTime(2027, 2, 1);
    expect(_stav('jelen', TypKategorie.samec, den).stav, StavLovu.mimo);
    expect(_stav('jelen', TypKategorie.samice, den).stav, StavLovu.mimo);
    expect(_stav('jelen', TypKategorie.do2let, den).stav, StavLovu.vDobe);
  });

  test('konec února v přestupném roce', () {
    expect(_stav('liska', TypKategorie.vse, DateTime(2028, 2, 28)).zbyva, 1);
    expect(_stav('liska', TypKategorie.vse, DateTime(2028, 2, 29)).zbyva, 0);
    expect(_stav('liska', TypKategorie.vse, DateTime(2028, 3, 1)).stav, StavLovu.mimo);
  });

  test('krocan má dvě období, slepice bažanta žádné', () {
    expect(_stav('krocan', TypKategorie.samec, DateTime(2027, 1, 1)).zacatek, DateTime(2027, 3, 15));
    expect(_stav('krocan', TypKategorie.samice, DateTime(2027, 1, 1)).zacatek, DateTime(2027, 10, 1));
    final slepice = _stav('bazant-obecny', TypKategorie.samice, _prosinec28);
    expect(slepice.stav, StavLovu.mimo);
    expect(slepice.zacatek, isNull);
  });

  test('navazující a překrývající se období se spojí', () {
    const k = KategorieDruhu(TypKategorie.vse, 'x', [
      DobaLovu(druh: 'x', skupina: SkupinaZvere.srstnata, obdobi: [Obdobi(1, 11, 31, 12), Obdobi(1, 1, 31, 1)]),
      DobaLovu(druh: 'x', skupina: SkupinaZvere.srstnata, obdobi: [Obdobi(15, 1, 10, 2)]),
    ]);
    expect(stavKategorie(k, DateTime(2026, 12, 31)).konec, DateTime(2027, 2, 10));
    expect(stavKategorie(k, DateTime(2026, 12, 31)).stav, StavLovu.vDobe);
  });

  test('dočasný § 2a se po 31. 3. 2030 neprodlouží', () {
    for (final klic in ['muflon', 'srnec', 'jelen', 'danek', 'sika-japonsky', 'sika-dybowskeho']) {
      for (final k in _druh(klic).kategorie) {
        expect(stavKategorie(k, DateTime(2030, 7, 1)).stav, StavLovu.neznamy, reason: '$klic ${k.nazev}');
      }
    }
    expect(_stav('kamzik', TypKategorie.vse, DateTime(2030, 11, 30)).zbyva, 0);
    expect(_stav('kamzik', TypKategorie.vse, DateTime(2030, 1, 5)).zacatek, DateTime(2030, 10, 1));
  });

  test('hledání bez diakritiky a podle názvu kategorie', () {
    expect(_vyber(const VyberDruhu(dotaz: 'loncak')), ['Prase divoké']);
    expect(_vyber(const VyberDruhu(dotaz: 'muflonka')), ['Muflon']);
    expect(_vyber(const VyberDruhu(dotaz: ' ZA ')), [
      'Koza bezoárová',
      'Zajíc polní',
      'Bažant obecný',
      'Bažant královský',
      'Hrdlička zahradní',
    ]);
    expect(_vyber(const VyberDruhu(dotaz: 'medvěd')), isEmpty);
  });

  test('řazení podle české abecedy a podle příštího začátku', () {
    final az = _vyber(const VyberDruhu(razeni: RazeniDruhu.az));
    expect(az.take(3), ['Bažant královský', 'Bažant obecný', 'Daněk skvrnitý']);
    expect(az.last, 'Zajíc polní');
    expect(_vyber(const VyberDruhu(razeni: RazeniDruhu.za)), az.reversed);
    expect(porovnejCesky('Chroust', 'Husa'), greaterThan(0));
    expect(porovnejCesky('Čáp', 'Cvrček'), greaterThan(0));
    expect(porovnejCesky('Čáp', 'Daněk'), lessThan(0));

    final zacatky = _vyber(const VyberDruhu(razeni: RazeniDruhu.zacatek));
    expect(zacatky.first, 'Srnec obecný'); // srnec od 1. 5.
    expect(zacatky.indexOf('Holub hřivnáč'), lessThan(zacatky.indexOf('Kachna divoká')));
    expect(zacatky.last, 'Zajíc polní'); // bez začátku, podle názvu
  });

  group('český čas', () {
    test('den se mění o české půlnoci', () {
      expect(ceskyDen(DateTime.utc(2026, 12, 31, 22, 59)), DateTime(2026, 12, 31));
      expect(ceskyDen(DateTime.utc(2026, 12, 31, 23)), DateTime(2027));
      expect(ceskyDen(DateTime.utc(2026, 7, 1, 22)), DateTime(2026, 7, 2));
    });

    test('obě změny času', () {
      expect(ceskyCas(DateTime.utc(2027, 3, 28, 0, 59)).hour, 1);
      expect(ceskyCas(DateTime.utc(2027, 3, 28, 1)).hour, 3);
      expect(ceskyCas(DateTime.utc(2027, 10, 31, 0)).hour, 2);
      expect(ceskyCas(DateTime.utc(2027, 10, 31, 1)).hour, 2);
      expect(jeLetniCas(DateTime.utc(2027, 10, 31, 0)), isTrue);
      expect(jeLetniCas(DateTime.utc(2027, 10, 31, 1)), isFalse);
    });

    test('začátek dne v létě, v zimě a v den změny', () {
      expect(zacatekDne(DateTime(2026, 12, 28)), DateTime.utc(2026, 12, 27, 23));
      expect(zacatekDne(DateTime(2026, 7, 1)), DateTime.utc(2026, 6, 30, 22));
      expect(zacatekDne(DateTime(2027, 3, 28)), DateTime.utc(2027, 3, 27, 23));
      expect(zacatekDne(DateTime(2027, 10, 31)), DateTime.utc(2027, 10, 30, 22));
      expect(dnuMezi(DateTime(2027, 3, 27), DateTime(2027, 3, 29)), 2);
    });
  });
}
