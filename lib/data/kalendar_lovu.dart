/// Kalendář dob lovu po druzích: stav kategorií k vybranému dni, hledání,
/// filtry, řazení a přehled blížících se konců.
///
/// Termíny tu nejsou zapsané podruhé. Berou se z tabulky [dobyLovu], kde má
/// společné pravidlo (například pro všechny tři husy) jeden řádek. Kalendář
/// z něj ukáže každý druh zvlášť.
library;

import '../core/cas.dart';
import 'doby_lovu.dart';

/// Kategorie, pro kterou se ukazuje stav. Věk a pohlaví jsou dvě různé věci,
/// proto má sele a lončák vlastní hodnotu a „zvěř do 2 let“ zahrnuje obě pohlaví.
enum TypKategorie { samec, samice, do2let, sele, loncak, vse }

enum StavLovu { vDobe, konci, mimo, neznamy }

/// Kolik dní před koncem se ukazuje upozornění.
const dniUpozorneni = 10;

/// Kategorie druhu a pravidla, která pro ni platí.
class KategorieDruhu {
  const KategorieDruhu(this.typ, this.nazev, this.pravidla, {this.bezDobyLovu = false});

  final TypKategorie typ;

  /// Myslivecký název, například Muflonka nebo Kňour.
  final String nazev;

  /// Pravidla včetně těch, která už nebo ještě neplatí. Prázdný seznam znamená,
  /// že termín neznáme.
  final List<DobaLovu> pravidla;

  /// Vyhláška pro kategorii žádnou dobu lovu nestanoví (slepice bažanta).
  final bool bezDobyLovu;
}

class DruhLovu {
  const DruhLovu({
    required this.klic,
    required this.nazev,
    required this.skupina,
    required this.kategorie,
    this.synonyma = const [],
  });

  final String klic;
  final String nazev;
  final SkupinaZvere skupina;
  final List<KategorieDruhu> kategorie;

  /// Další názvy pro hledání.
  final List<String> synonyma;

  bool get jePrase => klic == 'prase';

  /// Druh s jedním termínem společným pro všechny kategorie.
  bool get spolecnyTermin => kategorie.length == 1 && kategorie.single.typ == TypKategorie.vse;
}

/// Stav jedné kategorie k vybranému dni.
class StavKategorie {
  const StavKategorie(this.kategorie, this.stav, {this.celorocne = false, this.konec, this.zbyva, this.zacatek});

  final KategorieDruhu kategorie;
  final StavLovu stav;
  final bool celorocne;

  /// Poslední den běžícího období a počet dní do něj (0 = dnes).
  final DateTime? konec;
  final int? zbyva;

  /// Začátek dalšího období, pokud ho známe.
  final DateTime? zacatek;

  TypKategorie get typ => kategorie.typ;
  bool get vDobe => stav == StavLovu.vDobe || stav == StavLovu.konci;
}

/// Vyhodnotí kategorii k danému dni. Oba hraniční dny období se počítají.
StavKategorie stavKategorie(KategorieDruhu k, DateTime den) {
  final d = DateTime(den.year, den.month, den.day);
  final platna = k.pravidla.where((p) => p.platiK(d)).toList();
  final useky = _useky(k.pravidla, d);
  final zacatek = useky.where((u) => u.od.isAfter(d)).firstOrNull?.od;
  if (platna.isEmpty) {
    return k.bezDobyLovu ? StavKategorie(k, StavLovu.mimo) : StavKategorie(k, StavLovu.neznamy, zacatek: zacatek);
  }
  if (platna.any((p) => p.obdobi.any((o) => o.celorocne))) {
    return StavKategorie(k, StavLovu.vDobe, celorocne: true);
  }
  final ted = useky.where((u) => !u.od.isAfter(d) && !u.po.isBefore(d)).firstOrNull;
  if (ted == null) return StavKategorie(k, StavLovu.mimo, zacatek: zacatek);
  final zbyva = dnuMezi(d, ted.po);
  return StavKategorie(
    k,
    zbyva <= dniUpozorneni ? StavLovu.konci : StavLovu.vDobe,
    konec: ted.po,
    zbyva: zbyva,
    zacatek: zacatek,
  );
}

typedef _Usek = ({DateTime od, DateTime po});

/// Období pravidel kolem dne [den] jako skutečná data, oříznutá podle platnosti
/// předpisu. Překrývající se a přímo navazující období jsou spojená.
List<_Usek> _useky(List<DobaLovu> pravidla, DateTime den) {
  final vse = <_Usek>[
    for (final p in pravidla)
      for (final o in p.obdobi)
        for (var rok = den.year - 1; rok <= den.year + 1; rok++)
          ?_oriznute(p, DateTime(rok, o.odMesic, o.odDen), o.konecPro(DateTime(rok, o.odMesic, o.odDen))),
  ]..sort((a, b) => a.od.compareTo(b.od));
  final spojene = <_Usek>[];
  for (final u in vse) {
    final posledni = spojene.lastOrNull;
    if (posledni != null && !u.od.isAfter(posunDen(posledni.po, 1))) {
      if (u.po.isAfter(posledni.po)) spojene.last = (od: posledni.od, po: u.po);
    } else {
      spojene.add(u);
    }
  }
  return spojene;
}

_Usek? _oriznute(DobaLovu p, DateTime od, DateTime po) {
  if (p.platiOd case final x? when od.isBefore(x)) od = x;
  if (p.platiDo case final x? when po.isAfter(x)) po = x;
  return od.isAfter(po) ? null : (od: od, po: po);
}

// ---------------------------------------------------------------------------
// Druhy
// ---------------------------------------------------------------------------

List<DobaLovu> _pravidla(String druh, [String? kategorie]) => [
  for (final p in dobyLovu)
    if (p.druh == druh && (kategorie == null || p.kategorie == kategorie)) p,
];

DruhLovu _podlePohlavi(
  String klic,
  String nazev,
  String samec,
  String samice, {
  String? zdroj,
  List<String> synonyma = const [],
}) {
  final d = zdroj ?? nazev;
  String velke(String s) => s[0].toUpperCase() + s.substring(1);
  return DruhLovu(
    klic: klic,
    nazev: nazev,
    skupina: SkupinaZvere.sparkata,
    synonyma: synonyma,
    kategorie: [
      KategorieDruhu(TypKategorie.samec, velke(samec), _pravidla(d, samec)),
      KategorieDruhu(TypKategorie.samice, velke(samice), _pravidla(d, samice)),
      KategorieDruhu(TypKategorie.do2let, 'Zvěř do 2 let', _pravidla(d, 'zvěř do 2 let')),
    ],
  );
}

DruhLovu _spolecny(
  String klic,
  String nazev,
  SkupinaZvere skupina, {
  String? zdroj,
  List<String> synonyma = const [],
}) => DruhLovu(
  klic: klic,
  nazev: nazev,
  skupina: skupina,
  synonyma: synonyma,
  kategorie: [KategorieDruhu(TypKategorie.vse, 'Všechny kategorie', _pravidla(zdroj ?? nazev))],
);

DruhLovu _bazant(String klic, String nazev) => DruhLovu(
  klic: klic,
  nazev: nazev,
  skupina: SkupinaZvere.pernata,
  kategorie: [
    KategorieDruhu(TypKategorie.samec, 'Kohout', _pravidla(nazev, 'kohout')),
    const KategorieDruhu(TypKategorie.samice, 'Slepice', [], bezDobyLovu: true),
  ],
);

/// Všechny druhy ve výchozím pořadí. Prase je poslední ze spárkaté zvěře,
/// v přehledu má vlastní blok.
final List<DruhLovu> druhyLovu = () {
  const sp = SkupinaZvere.sparkata, sr = SkupinaZvere.srstnata, pe = SkupinaZvere.pernata;
  const sika = 'Sika japonský a Dybowského';
  const husa = 'Husa velká, polní a běločelá';
  const kuna = 'Kuna lesní a skalní';
  const strakaVrana = 'Straka obecná a vrána obecná';
  final prase = _pravidla('Prase divoké');
  return [
    _podlePohlavi('muflon', 'Muflon', 'muflon', 'muflonka', synonyma: const ['mufloní zvěř']),
    _podlePohlavi('srnec', 'Srnec obecný', 'srnec', 'srna', synonyma: const ['srnčí zvěř']),
    _podlePohlavi('jelen', 'Jelen evropský', 'jelen', 'laň', synonyma: const ['jelení zvěř']),
    _podlePohlavi('danek', 'Daněk skvrnitý', 'daněk', 'daněla', synonyma: const ['dančí zvěř']),
    _podlePohlavi('sika-japonsky', 'Sika japonský', 'jelen', 'laň', zdroj: sika),
    _podlePohlavi('sika-dybowskeho', 'Sika Dybowského', 'jelen', 'laň', zdroj: sika),
    _spolecny('jelenec', 'Jelenec běloocasý', sp, synonyma: const ['jelenec viržinský']),
    _spolecny('kamzik', 'Kamzík horský', sp, synonyma: const ['kamzice', 'kamzíče']),
    _spolecny('koza', 'Koza bezoárová', sp, synonyma: const ['kozel', 'kůzle']),
    DruhLovu(
      klic: 'prase',
      nazev: 'Prase divoké',
      skupina: sp,
      synonyma: const ['černá zvěř', 'divočák'],
      kategorie: [
        KategorieDruhu(TypKategorie.samec, 'Kňour', prase),
        KategorieDruhu(TypKategorie.samice, 'Bachyně', prase),
        KategorieDruhu(TypKategorie.sele, 'Sele', prase),
        KategorieDruhu(TypKategorie.loncak, 'Lončák', prase),
      ],
    ),
    _spolecny('zajic', 'Zajíc polní', sr),
    _spolecny('kralik', 'Králík divoký', sr),
    _spolecny('liska', 'Liška obecná', sr),
    _spolecny('kuna-lesni', 'Kuna lesní', sr, zdroj: kuna),
    _spolecny('kuna-skalni', 'Kuna skalní', sr, zdroj: kuna),
    _spolecny('jezevec', 'Jezevec lesní', sr),
    _spolecny('perlicka', 'Perlička obecná', pe),
    DruhLovu(
      klic: 'krocan',
      nazev: 'Krocan divoký',
      skupina: pe,
      kategorie: [
        KategorieDruhu(TypKategorie.samec, 'Krocan', _pravidla('Krocan divoký', 'krocan')),
        KategorieDruhu(TypKategorie.samice, 'Krůta', _pravidla('Krocan divoký', 'krůta')),
      ],
    ),
    _spolecny('husa-belocela', 'Husa běločelá', pe, zdroj: husa),
    _spolecny('husa-polni', 'Husa polní', pe, zdroj: husa),
    _spolecny('husa-velka', 'Husa velká', pe, zdroj: husa),
    _bazant('bazant-obecny', 'Bažant obecný'),
    _bazant('bazant-kralovsky', 'Bažant královský'),
    _spolecny('hrdlicka', 'Hrdlička zahradní', pe),
    _spolecny('holub', 'Holub hřivnáč', pe),
    _spolecny('kachna', 'Kachna divoká', pe),
    _spolecny('straka', 'Straka obecná', pe, zdroj: strakaVrana),
    _spolecny('vrana', 'Vrána obecná', pe, zdroj: strakaVrana),
    _spolecny('orebice', 'Orebice rudá', pe),
  ];
}();

/// Kolik druhů má v daný den v době lovu aspoň jednu kategorii.
int druhuVDobe(DateTime den, {List<DruhLovu>? druhy}) =>
    (druhy ?? druhyLovu).where((d) => d.kategorie.any((k) => stavKategorie(k, den).vDobe)).length;

// ---------------------------------------------------------------------------
// Hledání, filtry a řazení
// ---------------------------------------------------------------------------

enum FiltrStavu {
  vse('Vše', 'Vše'),
  vDobe('V době', 'V době lovu'),
  konci('Do 10 dnů', 'Končí do 10 dnů'),
  mimo('Mimo', 'Mimo dobu lovu');

  const FiltrStavu(this.kratce, this.nazev);
  final String kratce;
  final String nazev;
}

enum FiltrKategorie {
  vse('Všechny kategorie'),
  samci('Samci'),
  samice('Samice'),
  do2let('Zvěř do 2 let'),
  sele('Sele'),
  loncak('Lončák');

  const FiltrKategorie(this.nazev);
  final String nazev;
}

enum RazeniDruhu {
  vychozi('Výchozí pořadí'),
  az('Název A–Ž'),
  za('Název Ž–A'),
  konec('Nejbližší konec'),
  zacatek('Příští začátek');

  const RazeniDruhu(this.nazev);
  final String nazev;
}

/// Co má uživatel navolené nad seznamem.
class VyberDruhu {
  const VyberDruhu({
    this.skupina,
    this.kategorie = FiltrKategorie.vse,
    this.stav = FiltrStavu.vse,
    this.razeni = RazeniDruhu.vychozi,
    this.dotaz = '',
  });

  final SkupinaZvere? skupina;
  final FiltrKategorie kategorie;
  final FiltrStavu stav;
  final RazeniDruhu razeni;
  final String dotaz;

  /// Zužuje výběr kategorie uvnitř druhu? Pak tabulka ukazuje jen vyhovující.
  bool get jenCast => kategorie != FiltrKategorie.vse || stav != FiltrStavu.vse;

  VyberDruhu zmen({
    SkupinaZvere? Function()? skupina,
    FiltrKategorie? kategorie,
    FiltrStavu? stav,
    RazeniDruhu? razeni,
    String? dotaz,
  }) => VyberDruhu(
    skupina: skupina == null ? this.skupina : skupina(),
    kategorie: kategorie ?? this.kategorie,
    stav: stav ?? this.stav,
    razeni: razeni ?? this.razeni,
    dotaz: dotaz ?? this.dotaz,
  );
}

/// Druh ve výsledku: stav všech kategorií a z nich ty, které vyhověly výběru.
class RadekDruhu {
  const RadekDruhu(this.druh, this.stavy, this.vyhovuje);

  final DruhLovu druh;
  final List<StavKategorie> stavy;
  final List<StavKategorie> vyhovuje;
}

/// Text bez háčků a čárek, malými písmeny.
String bezDiakritiky(String s) {
  const z = 'áäčďéěíĺľňóôöŕřšťúůüýž';
  const na = 'aacdeeillnooorrstuuuyz';
  final buf = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = z.indexOf(ch);
    buf.write(i < 0 ? ch : na[i]);
  }
  return buf.toString();
}

bool _vyhovujeKategorii(DruhLovu d, TypKategorie typ, FiltrKategorie filtr) => switch (filtr) {
  FiltrKategorie.vse => true,
  // Společný termín platí pro obě pohlaví.
  FiltrKategorie.samci => typ == TypKategorie.samec || typ == TypKategorie.vse,
  FiltrKategorie.samice => typ == TypKategorie.samice || typ == TypKategorie.vse,
  FiltrKategorie.do2let =>
    typ == TypKategorie.do2let ||
        typ == TypKategorie.sele ||
        typ == TypKategorie.loncak ||
        (typ == TypKategorie.vse && d.skupina == SkupinaZvere.sparkata),
  FiltrKategorie.sele => typ == TypKategorie.sele,
  FiltrKategorie.loncak => typ == TypKategorie.loncak,
};

bool _vyhovujeStavu(StavKategorie s, FiltrStavu filtr) => switch (filtr) {
  FiltrStavu.vse => true,
  FiltrStavu.vDobe => s.vDobe,
  FiltrStavu.konci => s.stav == StavLovu.konci,
  FiltrStavu.mimo => s.stav == StavLovu.mimo,
};

/// Druhy odpovídající výběru. Kategorie i stav musí splnit tatáž kategorie
/// druhu, proto se nejdřív vyberou kategorie a teprve pak druhy.
List<RadekDruhu> vyberDruhy(DateTime den, VyberDruhu vyber, {List<DruhLovu>? druhy}) {
  final dotaz = bezDiakritiky(vyber.dotaz.trim());
  final radky = <RadekDruhu>[];
  for (final d in druhy ?? druhyLovu) {
    if (vyber.skupina != null && d.skupina != vyber.skupina) continue;
    final nazvy = [d.nazev, for (final k in d.kategorie) k.nazev, ...d.synonyma].join(' ');
    if (dotaz.isNotEmpty && !bezDiakritiky(nazvy).contains(dotaz)) continue;
    final stavy = [for (final k in d.kategorie) stavKategorie(k, den)];
    final vyhovuje = [
      for (final s in stavy)
        if (_vyhovujeKategorii(d, s.typ, vyber.kategorie) && _vyhovujeStavu(s, vyber.stav)) s,
    ];
    if (vyhovuje.isNotEmpty) radky.add(RadekDruhu(d, stavy, vyhovuje));
  }

  DateTime? nejblizsi(RadekDruhu r, DateTime? Function(StavKategorie) datum) =>
      r.vyhovuje.map(datum).nonNulls.fold(null, (a, b) => a == null || b.isBefore(a) ? b : a);
  int nazev(RadekDruhu a, RadekDruhu b) => porovnejCesky(a.druh.nazev, b.druh.nazev);
  int datum(RadekDruhu a, RadekDruhu b, DateTime? Function(StavKategorie) podle) {
    final x = nejblizsi(a, podle), y = nejblizsi(b, podle);
    if (x == null || y == null) return x == y ? nazev(a, b) : (x == null ? 1 : -1);
    final c = x.compareTo(y);
    return c == 0 ? nazev(a, b) : c;
  }

  switch (vyber.razeni) {
    case RazeniDruhu.vychozi:
      break;
    case RazeniDruhu.az:
      radky.sort(nazev);
    case RazeniDruhu.za:
      radky.sort((a, b) => nazev(b, a));
    case RazeniDruhu.konec:
      radky.sort((a, b) => datum(a, b, (s) => s.konec));
    case RazeniDruhu.zacatek:
      radky.sort((a, b) => datum(a, b, (s) => s.vDobe ? null : s.zacatek));
  }
  return radky;
}

/// Porovnání podle české abecedy (č za c, ch za h, ř za r, š za s, ž za z).
/// Háčky a čárky ostatních písmen rozhodují jen při shodě.
int porovnejCesky(String a, String b) {
  final c = _klicRazeni(a).compareTo(_klicRazeni(b));
  return c == 0 ? a.compareTo(b) : c;
}

String _klicRazeni(String s) {
  // „~“ je v tabulce znaků až za písmeny, takže č stojí za cz a před d.
  const zvlastni = {'č': 'c~', 'ř': 'r~', 'š': 's~', 'ž': 'z~'};
  final buf = StringBuffer();
  for (final ch in s.toLowerCase().replaceAll('ch', 'h~').split('')) {
    buf.write(zvlastni[ch] ?? bezDiakritiky(ch));
  }
  return buf.toString();
}

// ---------------------------------------------------------------------------
// Co končí
// ---------------------------------------------------------------------------

/// Kterých kategorií druhu se konec týká.
enum RozsahKonce {
  samice('Pouze dospělé samice'),
  samci('Pouze dospělí samci'),
  dospeli('Dospělí obou pohlaví'),
  vse('Všechny kategorie'),
  krocan('Pouze krocan'),
  krocanKruta('Krocan i krůta'),
  kruta('Pouze krůta'),
  kohout('Pouze kohout');

  const RozsahKonce(this.nazev);
  final String nazev;
}

typedef KonciciDruh = ({DruhLovu druh, String nazev});

/// Všechno, co končí ve stejný den, seskupené podle dotčených kategorií.
class KonecObdobi {
  const KonecObdobi(this.datum, this.zbyva, this.skupiny);

  final DateTime datum;
  final int zbyva;
  final Map<RozsahKonce, List<KonciciDruh>> skupiny;

  int get druhu => skupiny.values.fold(0, (n, s) => n + s.length);
}

/// Konce všech právě běžících období, od nejbližšího. Celoroční lov konec nemá.
List<KonecObdobi> coKonci(DateTime den, {List<DruhLovu>? druhy}) {
  final podleData = <DateTime, Map<RozsahKonce, List<KonciciDruh>>>{};
  for (final d in druhy ?? druhyLovu) {
    final podleKonce = <DateTime, List<StavKategorie>>{};
    for (final k in d.kategorie) {
      final s = stavKategorie(k, den);
      if (s.konec case final konec?) (podleKonce[konec] ??= []).add(s);
    }
    podleKonce.forEach((konec, stavy) {
      final rozsah = _rozsah(d, stavy);
      // U dospělých jednoho pohlaví je název kategorie přesnější než název druhu.
      final nazev = rozsah == RozsahKonce.samice || rozsah == RozsahKonce.samci
          ? stavy.single.kategorie.nazev
          : d.nazev;
      ((podleData[konec] ??= {})[rozsah] ??= []).add((druh: d, nazev: nazev));
    });
  }
  final data = podleData.keys.toList()..sort();
  return [for (final d in data) KonecObdobi(d, dnuMezi(den, d), podleData[d]!)];
}

RozsahKonce _rozsah(DruhLovu d, List<StavKategorie> stavy) {
  final jedna = stavy.length == 1 ? stavy.single.typ : null;
  if (d.klic == 'krocan') {
    return switch (jedna) {
      TypKategorie.samec => RozsahKonce.krocan,
      TypKategorie.samice => RozsahKonce.kruta,
      _ => RozsahKonce.krocanKruta,
    };
  }
  if (stavy.length == d.kategorie.length) return RozsahKonce.vse;
  if (d.skupina == SkupinaZvere.pernata) return RozsahKonce.kohout;
  return switch (jedna) {
    TypKategorie.samec => RozsahKonce.samci,
    TypKategorie.samice => RozsahKonce.samice,
    _ => RozsahKonce.dospeli,
  };
}
