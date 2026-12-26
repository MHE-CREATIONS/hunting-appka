/// Doby lovu podle vyhlášky č. 245/2002 Sb., o době lovu jednotlivých druhů
/// zvěře, ve znění vyhlášky č. 64/2025 Sb. (účinné od 1. 4. 2025).
///
/// Tabulka je převzatá z návrhu aplikace (přehled ČMMJ porovnaný s textem
/// novely, stav k 28. 11. 2026). Dočasné doby podle § 2a platí do 31. 3. 2030,
/// proto mají pravidla datum platnosti a po něm se automaticky přestanou
/// používat.
library;

enum SkupinaZvere {
  sparkata('Spárkatá zvěř'),
  srstnata('Srstnatá zvěř'),
  pernata('Pernatá zvěř');

  const SkupinaZvere(this.nazev);
  final String nazev;
}

/// Kategorie z pohledu pohlaví a věku (pro ikony ♂, ♀ a mláďata).
enum KategorieLovu {
  samec('samec'),
  samice('samice'),
  mlade('mládě / zvěř do 2 let'),
  vse('všechny kategorie');

  const KategorieLovu(this.nazev);
  final String nazev;
}

/// Období v roce, např. 1. 7. – 31. 1. (přes Nový rok). Den 0 jako konec
/// znamená poslední den měsíce (pro „konec února“).
class Obdobi {
  const Obdobi(this.odDen, this.odMesic, this.doDen, this.doMesic);

  const Obdobi.celorocne() : odDen = 1, odMesic = 1, doDen = 31, doMesic = 12;

  final int odDen;
  final int odMesic;
  final int doDen;
  final int doMesic;

  bool get celorocne => odDen == 1 && odMesic == 1 && doDen == 31 && doMesic == 12;

  static int _posledniDen(int rok, int mesic) => DateTime(rok, mesic + 1, 0).day;

  int _konecDen(int rok) => doDen == 0 ? _posledniDen(rok, doMesic) : doDen;

  bool _prechaziRok() => odMesic > doMesic || (odMesic == doMesic && odDen > doDen && doDen != 0);

  bool obsahuje(DateTime d) {
    final k = d.month * 100 + d.day;
    final od = odMesic * 100 + odDen;
    final konec = doMesic * 100 + _konecDen(d.year);
    return _prechaziRok() ? (k >= od || k <= konec) : (k >= od && k <= konec);
  }

  /// Poslední den období, které zahrnuje [d].
  DateTime konecPro(DateTime d) {
    var rok = d.year;
    if (_prechaziRok() && d.month * 100 + d.day >= odMesic * 100 + odDen) rok++;
    return DateTime(rok, doMesic, _konecDen(rok));
  }

  /// Nejbližší začátek období po dni [d] (včetně).
  DateTime pristiZacatek(DateTime d) {
    final letos = DateTime(d.year, odMesic, odDen);
    final den = DateTime(d.year, d.month, d.day);
    return letos.isBefore(den) ? DateTime(d.year + 1, odMesic, odDen) : letos;
  }

  String get text {
    if (celorocne) return 'celoročně';
    final konec = doDen == 0 ? (doMesic == 2 ? 'konec února' : 'konec měsíce $doMesic.') : '$doDen. $doMesic.';
    return '$odDen. $odMesic. – $konec';
  }
}

class DobaLovu {
  const DobaLovu({
    required this.druh,
    required this.skupina,
    required this.obdobi,
    this.kategorie,
    this.poznamka,
    this.vyhled,
    this.ustanoveni,
    this.platiOd,
    this.platiDo,
  });

  final String druh;
  final String? kategorie;
  final SkupinaZvere skupina;
  final List<Obdobi> obdobi;

  /// Výjimky a omezení (bažantnice, lov na tahu…).
  final String? poznamka;

  /// Budoucí změna pravidla. Ukazuje se jen v detailu druhu.
  final String? vyhled;
  final String? ustanoveni;
  final DateTime? platiOd;
  final DateTime? platiDo;

  String get nazev => kategorie == null ? druh : '$druh, $kategorie';

  KategorieLovu get kategorieLovu => switch (kategorie) {
    'jelen' || 'daněk' || 'muflon' || 'srnec' || 'kohout' || 'krocan' => KategorieLovu.samec,
    'laň' || 'daněla' || 'muflonka' || 'srna' || 'krůta' => KategorieLovu.samice,
    'zvěř do 2 let' => KategorieLovu.mlade,
    _ => KategorieLovu.vse,
  };

  /// Kategorie jako ikony. Pravidlo pro více kategorií najednou vrátí všechny
  /// tři, druh bez rozlišení pohlaví a věku prázdný seznam.
  List<KategorieLovu> get ikonyKategorii => switch (kategorie) {
    'všechny kategorie' ||
    'jelen, laň, kolouch' ||
    'kamzík, kamzice, kamzíče' ||
    'kozel, koza, kůzle' => const [KategorieLovu.samec, KategorieLovu.samice, KategorieLovu.mlade],
    null => const [],
    _ => [kategorieLovu],
  };

  bool platiK(DateTime d) {
    final den = DateTime(d.year, d.month, d.day);
    return (platiOd == null || !den.isBefore(platiOd!)) && (platiDo == null || !den.isAfter(platiDo!));
  }

  bool lzeLovit(DateTime d) => platiK(d) && obdobi.any((o) => o.obsahuje(d));

  /// Období, které právě platí (nebo null).
  Obdobi? obdobiK(DateTime d) => obdobi.where((o) => o.obsahuje(d)).firstOrNull;

  /// Kolik dní zbývá do konce právě běžícího období (0 = poslední den).
  /// Null, když se teď lovit nesmí nebo doba lovu platí celý rok.
  int? dniDoKonce(DateTime d) {
    final o = platiK(d) ? obdobiK(d) : null;
    if (o == null || o.celorocne) return null;
    final k = o.konecPro(d);
    return DateTime.utc(k.year, k.month, k.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
  }

  /// Nejbližší začátek některého z období po dni [d].
  DateTime pristiZacatek(DateTime d) => obdobi.map((o) => o.pristiZacatek(d)).reduce((a, b) => a.isBefore(b) ? a : b);

  String get textObdobi => obdobi.map((o) => o.text).join(' a ');
}

final _do2030 = DateTime(2030, 3, 31);
final _od2030 = DateTime(2030, 4, 1);

/// Zdroj, uvedený v aplikaci u přehledu.
const zdrojDobLovu =
    'Vyhláška č. 245/2002 Sb., o době lovu jednotlivých druhů zvěře, ve znění vyhlášky č. 64/2025 Sb. '
    '(účinné od 1. 4. 2025). Dočasné doby podle § 2a platí do 31. 3. 2030.';

const vyjimkyDobLovu = [
  'V oboře lze celoročně lovit druhy, pro které byla obora zřízena (§ 2 odst. 1).',
  'V oblastech chovu tetřeva, tetřívka, jeřábka a koroptve lze celoročně lovit lišku, kuny a jezevce (§ 2 odst. 2).',
  'V oplocených vinicích lze celoročně lovit zajíce a králíka (§ 2 odst. 3).',
  'Zajíce lze na stejném honebním pozemku lovit jen jednou ročně, bažanta dvakrát (§ 3 odst. 1).',
  'Zvláště chráněná zvěř (např. los, vlk, rys, medvěd, tetřev) se lovit nesmí.',
];

final dobyLovu = <DobaLovu>[
  // Spárkatá
  const DobaLovu(
    druh: 'Jelen evropský',
    kategorie: 'jelen',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 7, 31, 1)],
  ),
  const DobaLovu(
    druh: 'Jelen evropský',
    kategorie: 'laň',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 8, 31, 1)],
    ustanoveni: '§ 2a odst. 1',
  ),
  DobaLovu(
    druh: 'Jelen evropský',
    kategorie: 'zvěř do 2 let',
    skupina: SkupinaZvere.sparkata,
    obdobi: const [Obdobi.celorocne()],
    ustanoveni: '§ 2a',
    platiDo: _do2030,
  ),
  const DobaLovu(
    druh: 'Daněk skvrnitý',
    kategorie: 'daněk',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 7, 31, 1)],
  ),
  const DobaLovu(
    druh: 'Daněk skvrnitý',
    kategorie: 'daněla',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 8, 31, 1)],
    ustanoveni: '§ 2a odst. 1',
  ),
  DobaLovu(
    druh: 'Daněk skvrnitý',
    kategorie: 'zvěř do 2 let',
    skupina: SkupinaZvere.sparkata,
    obdobi: const [Obdobi.celorocne()],
    ustanoveni: '§ 2a',
    platiDo: _do2030,
  ),
  const DobaLovu(
    druh: 'Sika japonský a Dybowského',
    kategorie: 'jelen',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 7, 31, 1)],
  ),
  const DobaLovu(
    druh: 'Sika japonský a Dybowského',
    kategorie: 'laň',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 8, 31, 1)],
    ustanoveni: '§ 2 odst. 1',
  ),
  DobaLovu(
    druh: 'Sika japonský a Dybowského',
    kategorie: 'zvěř do 2 let',
    skupina: SkupinaZvere.sparkata,
    obdobi: const [Obdobi.celorocne()],
    ustanoveni: '§ 2a',
    platiDo: _do2030,
  ),
  const DobaLovu(
    druh: 'Muflon',
    kategorie: 'muflon',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 7, 31, 3)],
    ustanoveni: '§ 2a odst. 1',
  ),
  const DobaLovu(
    druh: 'Muflon',
    kategorie: 'muflonka',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 7, 31, 12)],
    ustanoveni: '§ 2a odst. 1',
  ),
  DobaLovu(
    druh: 'Muflon',
    kategorie: 'zvěř do 2 let',
    skupina: SkupinaZvere.sparkata,
    obdobi: const [Obdobi.celorocne()],
    ustanoveni: '§ 2a',
    platiDo: _do2030,
  ),
  const DobaLovu(
    druh: 'Srnec obecný',
    kategorie: 'srnec',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 5, 30, 9)],
    ustanoveni: '§ 2 odst. 1',
  ),
  const DobaLovu(
    druh: 'Srnec obecný',
    kategorie: 'srna',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 8, 31, 12)],
    ustanoveni: '§ 2 odst. 1',
  ),
  DobaLovu(
    druh: 'Srnec obecný',
    kategorie: 'zvěř do 2 let',
    skupina: SkupinaZvere.sparkata,
    obdobi: const [Obdobi.celorocne()],
    ustanoveni: '§ 2a',
    platiDo: _do2030,
  ),
  const DobaLovu(
    druh: 'Jelenec běloocasý',
    kategorie: 'jelen, laň, kolouch',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 9, 31, 12)],
    ustanoveni: '§ 2a odst. 1',
  ),
  DobaLovu(
    druh: 'Kamzík horský',
    kategorie: 'kamzík, kamzice, kamzíče',
    skupina: SkupinaZvere.sparkata,
    obdobi: const [Obdobi(1, 10, 31, 12)],
    ustanoveni: '§ 2a',
    vyhled: 'Od 1. 4. 2030 bude doba lovu končit už 30. 11.',
    platiDo: _do2030,
  ),
  DobaLovu(
    druh: 'Kamzík horský',
    kategorie: 'kamzík, kamzice, kamzíče',
    skupina: SkupinaZvere.sparkata,
    obdobi: const [Obdobi(1, 10, 30, 11)],
    ustanoveni: '§ 1',
    platiOd: _od2030,
  ),
  const DobaLovu(
    druh: 'Koza bezoárová',
    kategorie: 'kozel, koza, kůzle',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi(1, 9, 31, 12)],
    ustanoveni: '§ 2 odst. 1',
  ),
  const DobaLovu(
    druh: 'Prase divoké',
    kategorie: 'všechny kategorie',
    skupina: SkupinaZvere.sparkata,
    obdobi: [Obdobi.celorocne()],
  ),
  // Srstnatá
  const DobaLovu(
    druh: 'Jezevec lesní',
    skupina: SkupinaZvere.srstnata,
    obdobi: [Obdobi(1, 9, 30, 11)],
    ustanoveni: '§ 2 odst. 2',
  ),
  const DobaLovu(
    druh: 'Liška obecná',
    skupina: SkupinaZvere.srstnata,
    obdobi: [Obdobi(1, 7, 0, 2)],
    ustanoveni: '§ 2 odst. 2',
  ),
  const DobaLovu(
    druh: 'Kuna lesní a skalní',
    skupina: SkupinaZvere.srstnata,
    obdobi: [Obdobi(1, 11, 0, 2)],
    ustanoveni: '§ 2 odst. 2',
  ),
  const DobaLovu(
    druh: 'Zajíc polní',
    skupina: SkupinaZvere.srstnata,
    obdobi: [Obdobi(1, 11, 31, 12)],
    ustanoveni: '§ 2 odst. 3 a 5',
    poznamka: 'Na stejném honebním pozemku jen jednou ročně.',
  ),
  const DobaLovu(
    druh: 'Králík divoký',
    skupina: SkupinaZvere.srstnata,
    obdobi: [Obdobi(1, 9, 31, 12)],
    ustanoveni: '§ 2 odst. 3',
  ),
  // Pernatá
  const DobaLovu(
    druh: 'Bažant obecný',
    kategorie: 'kohout',
    skupina: SkupinaZvere.pernata,
    obdobi: [Obdobi(16, 10, 31, 1)],
    poznamka: 'V bažantnici celoročně.',
  ),
  const DobaLovu(
    druh: 'Bažant královský',
    kategorie: 'kohout',
    skupina: SkupinaZvere.pernata,
    obdobi: [Obdobi(16, 10, 15, 3)],
    poznamka: 'V bažantnici celoročně.',
  ),
  const DobaLovu(
    druh: 'Krocan divoký',
    kategorie: 'krocan',
    skupina: SkupinaZvere.pernata,
    obdobi: [Obdobi(1, 10, 31, 12), Obdobi(15, 3, 15, 4)],
    poznamka: 'V bažantnici celoročně.',
  ),
  const DobaLovu(
    druh: 'Krocan divoký',
    kategorie: 'krůta',
    skupina: SkupinaZvere.pernata,
    obdobi: [Obdobi(1, 10, 31, 12)],
    poznamka: 'V bažantnici celoročně.',
  ),
  const DobaLovu(
    druh: 'Orebice rudá',
    skupina: SkupinaZvere.pernata,
    obdobi: [Obdobi(1, 9, 0, 2)],
    poznamka: 'V bažantnici celoročně.',
  ),
  const DobaLovu(
    druh: 'Perlička obecná',
    skupina: SkupinaZvere.pernata,
    obdobi: [Obdobi(16, 10, 31, 12)],
    poznamka: 'V bažantnici celoročně.',
  ),
  const DobaLovu(
    druh: 'Husa velká, polní a běločelá',
    skupina: SkupinaZvere.pernata,
    obdobi: [Obdobi(16, 8, 15, 1)],
    poznamka: 'Lov na tahu jen ve středu, sobotu a neděli.',
  ),
  const DobaLovu(
    druh: 'Kachna divoká',
    skupina: SkupinaZvere.pernata,
    obdobi: [Obdobi(1, 9, 30, 11)],
    poznamka: 'Lov na tahu jen ve středu a sobotu.',
  ),
  const DobaLovu(druh: 'Holub hřivnáč', skupina: SkupinaZvere.pernata, obdobi: [Obdobi(1, 8, 31, 10)]),
  const DobaLovu(druh: 'Hrdlička zahradní', skupina: SkupinaZvere.pernata, obdobi: [Obdobi(16, 10, 15, 2)]),
  const DobaLovu(druh: 'Straka obecná a vrána obecná', skupina: SkupinaZvere.pernata, obdobi: [Obdobi(1, 7, 0, 2)]),
];

/// Pravidla platná k danému dni (bez těch, kterým skončila nebo nezačala platnost).
List<DobaLovu> pravidlaK(DateTime d) => dobyLovu.where((p) => p.platiK(d)).toList();

/// Co lze lovit v daný den v běžné honitbě (bez obory a bažantnice).
List<DobaLovu> lzeLovitDnes(DateTime d) => dobyLovu.where((p) => p.lzeLovit(d)).toList();

/// Doby lovu, které začnou do [dni] dnů.
List<(DobaLovu, DateTime)> brzyZacina(DateTime d, {int dni = 30}) {
  final den = DateTime(d.year, d.month, d.day);
  final vysledek = <(DobaLovu, DateTime)>[];
  for (final p in pravidlaK(d)) {
    if (p.lzeLovit(d)) continue;
    final zacatky = p.obdobi.map((o) => o.pristiZacatek(den)).toList()..sort();
    final z = zacatky.first;
    if (z.difference(den).inDays <= dni && p.platiK(z)) vysledek.add((p, z));
  }
  vysledek.sort((a, b) => a.$2.compareTo(b.$2));
  return vysledek;
}
