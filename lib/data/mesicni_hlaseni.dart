/// Měsíční hlášení o plnění plánu mysliveckého hospodaření podle formuláře
/// Mysl 8 (příloha č. 8 vyhlášky č. 553/2004 Sb.). Uživatel honitby ho podává
/// do 5. dne následujícího měsíce, není-li s úřadem dohodnuto jinak (§ 36
/// odst. 4 zákona č. 449/2001 Sb., o myslivosti). Ověřeno 28. 12. 2026.
library;

import 'databaze.dart';
import 'plan_lovu.dart';
import 'typy.dart';
import 'zverina.dart';

/// Řádek formuláře. [druh] je druh v aplikaci, null = aplikace ho nevede.
typedef RadekFormulare = ({String nazev, String? druh});

/// Spárkatá zvěř v pořadí formuláře. Siky má formulář na dvou řádcích,
/// aplikace je vede jako jeden druh, proto mají společný řádek.
const radkySparkate = <RadekFormulare>[
  (nazev: 'jelen evropský', druh: 'Jelen evropský'),
  (nazev: 'daněk skvrnitý', druh: 'Daněk skvrnitý'),
  (nazev: 'srnec obecný', druh: 'Srnec obecný'),
  (nazev: 'muflon', druh: 'Muflon'),
  (nazev: 'prase divoké', druh: 'Prase divoké'),
  (nazev: 'jelenec běloocasý', druh: 'Jelenec běloocasý'),
  (nazev: 'kamzík horský', druh: 'Kamzík horský'),
  (nazev: 'sika japonský, sika Dybowského', druh: 'Sika japonský a Dybowského'),
];

/// Drobná zvěř v pořadí formuláře. Tři druhy hus vede aplikace společně.
const radkyDrobne = <RadekFormulare>[
  (nazev: 'zajíc polní', druh: 'Zajíc polní'),
  (nazev: 'králík divoký', druh: 'Králík divoký'),
  (nazev: 'bažant obecný', druh: 'Bažant obecný'),
  (nazev: 'bažant královský', druh: 'Bažant královský'),
  (nazev: 'kachna divoká', druh: 'Kachna divoká'),
  (nazev: 'polák velký', druh: null),
  (nazev: 'polák chocholačka', druh: null),
  (nazev: 'lyska černá', druh: null),
  (nazev: 'husa velká, polní, běločelá', druh: 'Husa velká, polní a běločelá'),
  (nazev: 'holub hřivnáč', druh: 'Holub hřivnáč'),
  (nazev: 'krocan divoký', druh: 'Krocan divoký'),
];

/// Druhy, u kterých formulář dělí kusy podle pohlaví a na divokou populaci
/// a voliérový chov. U ostatní drobné zvěře má v těchto sloupcích křížky.
const druhySPuvodem = {'Bažant obecný', 'Bažant královský', 'Kachna divoká', 'Krocan divoký'};

/// Počty jednoho druhu ve sloupcích formuláře.
class PoctyHlaseni {
  PoctyHlaseni(List<Ulovek> kusy)
    : celkem = kusy.length,
      samciTridy = [for (var t = 1; t <= 3; t++) kusy.where((u) => klicKusu(u) == 'samec$t').length],
      samci = kusy.where((u) => !_jeMlade(u) && _pohlavi(u) == Pohlavi.samec).length,
      samice = kusy.where((u) => !_jeMlade(u) && _pohlavi(u) == Pohlavi.samice).length,
      mladata = kusy.where(_jeMlade).length;

  final int celkem;
  final List<int> samciTridy;
  final int samci;
  final int samice;
  final int mladata;

  static bool _jeMlade(Ulovek u) => klicKusu(u) == 'mlade';

  /// Pohlaví z kategorie (srna, kohout…), jinak zadané u úlovku.
  static Pohlavi _pohlavi(Ulovek u) =>
      kategorieDruhu(u.druh).where((k) => k.nazev == u.kategorie).firstOrNull?.pohlavi ?? u.pohlavi;
}

typedef RadekHlaseni = ({RadekFormulare radek, PoctyHlaseni mesic, PoctyHlaseni kumulativne});

class MesicniHlaseni {
  const MesicniHlaseni({
    required this.honitba,
    required this.rok,
    required this.mesic,
    required this.sparkata,
    required this.drobna,
    required this.nezarazeno,
    required this.mimoFormular,
    required this.zMinulehoPlanu,
  });

  final Honitba honitba;
  final int rok;
  final int mesic;
  final List<RadekHlaseni> sparkata;
  final List<RadekHlaseni> drobna;

  /// Spárkatá zvěř bez pohlaví nebo věku: je jen ve sloupci Celkem.
  final List<Ulovek> nezarazeno;

  /// Druhy ulovené v měsíci, které formulář nemá (liška, kuna…), s počtem.
  final Map<String, int> mimoFormular;

  /// Selata, lončáci a krocani ulovení 1.–24. 4. patří ještě do minulého
  /// plánu, proto jsou v měsíci, ale ne v součtu od počátku.
  final int zMinulehoPlanu;

  /// Poslední den, kdy se má hlášení podat.
  DateTime get termin => DateTime(rok, mesic + 1, 5);
}

/// Sestaví hlášení z úlovků honitby. Počítají se i dohledané a nalezené
/// uhynulé kusy, stejně jako do plnění plánu (§ 37 zákona).
MesicniHlaseni sestavHlaseni({
  required Honitba honitba,
  required int rok,
  required int mesic,
  required List<Ulovek> ulovky,
}) {
  final zacatek = DateTime(rok, mesic);
  final konec = DateTime(rok, mesic + 1);
  final sezona = sezonaDne(DateTime(rok, mesic, 28));
  final jeji = ulovky.where((u) => u.honitbaId == honitba.id && u.datum.isBefore(konec)).toList();
  final vMesici = jeji.where((u) => !u.datum.isBefore(zacatek)).toList();
  final odPocatku = jeji.where((u) => sezonaKusu(u) == sezona).toList();

  List<RadekHlaseni> radky(List<RadekFormulare> formular) => [
    for (final r in formular)
      (
        radek: r,
        mesic: PoctyHlaseni(vMesici.where((u) => u.druh == r.druh).toList()),
        kumulativne: PoctyHlaseni(odPocatku.where((u) => u.druh == r.druh).toList()),
      ),
  ];

  final veFormulari = {...radkySparkate, ...radkyDrobne}.map((r) => r.druh).toSet();
  final mimo = <String, int>{};
  for (final u in vMesici.where((u) => !veFormulari.contains(u.druh))) {
    mimo.update(u.druh, (n) => n + 1, ifAbsent: () => 1);
  }
  return MesicniHlaseni(
    honitba: honitba,
    rok: rok,
    mesic: mesic,
    sparkata: radky(radkySparkate),
    drobna: radky(radkyDrobne),
    nezarazeno: {...vMesici, ...odPocatku}.where((u) => jeSparkata(u.druh) && klicKusu(u) == null).toList(),
    mimoFormular: mimo,
    zMinulehoPlanu: vMesici.where((u) => veFormulari.contains(u.druh) && sezonaKusu(u) != sezona).length,
  );
}

/// Měsíc, za který se hlášení podává teď: ten předchozí.
DateTime mesicKPodani(DateTime ted) => DateTime(ted.year, ted.month - 1);

const nazvyMesicu = [
  'leden', 'únor', 'březen', 'duben', 'květen', 'červen', //
  'červenec', 'srpen', 'září', 'říjen', 'listopad', 'prosinec',
];
