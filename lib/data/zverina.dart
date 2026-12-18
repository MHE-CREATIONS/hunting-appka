/// Pravidla pro nakládání s ulovenou zvěří, ze kterých aplikace skládá
/// upozornění u úlovku. Zdroje (ověřeno 29. 11. 2026):
///  - zákon č. 449/2001 Sb., o myslivosti, § 49 a § 51 (znění od 1. 1. 2026),
///  - zákon č. 166/1999 Sb., veterinární zákon (vyšetření proškolenou osobou od 1. 4. 2025),
///  - příručka SVS „Co s ulovenou zvěřinou“ (aktualizace březen 2026),
///  - SVS vzor objednávky č. 7, vyšetření na svalovce (19. 12. 2025).
/// Upozornění jsou pomůcka, rozhoduje znění předpisů a pokyny veterinární správy.
library;

import 'databaze.dart';
import 'doby_lovu.dart';
import 'typy.dart';

/// Druhy pro výběr u úlovku (z tabulky dob lovu), plus nalezené druhy mimo ni.
List<String> get druhyZvere => {for (final d in dobyLovu) d.druh, 'Jiný druh'}.toList();

/// Kategorie úlovku: název, pohlaví (když z názvu plyne) a zda jde o mládě.
class KategorieZvere {
  const KategorieZvere(this.nazev, {this.pohlavi, this.mlade = false});

  final String nazev;

  /// Pohlaví určené kategorií. Null = u mláďat se volí zvlášť.
  final Pohlavi? pohlavi;
  final bool mlade;
}

const _jelenovite = [
  KategorieZvere('jelen', pohlavi: Pohlavi.samec),
  KategorieZvere('laň', pohlavi: Pohlavi.samice),
  KategorieZvere('kolouch', mlade: true),
];

/// Kategorie podle druhu. Druhy bez kategorií (liška, zajíc…) mají jen pohlaví.
const kategorieZvere = <String, List<KategorieZvere>>{
  'Jelen evropský': _jelenovite,
  'Sika japonský a Dybowského': _jelenovite,
  'Jelenec běloocasý': _jelenovite,
  'Daněk skvrnitý': [
    KategorieZvere('daněk', pohlavi: Pohlavi.samec),
    KategorieZvere('daněla', pohlavi: Pohlavi.samice),
    KategorieZvere('daňče', mlade: true),
  ],
  'Muflon': [
    KategorieZvere('muflon', pohlavi: Pohlavi.samec),
    KategorieZvere('muflonka', pohlavi: Pohlavi.samice),
    KategorieZvere('jehně', mlade: true),
  ],
  'Srnec obecný': [
    KategorieZvere('srnec', pohlavi: Pohlavi.samec),
    KategorieZvere('srna', pohlavi: Pohlavi.samice),
    KategorieZvere('srnče', mlade: true),
  ],
  'Kamzík horský': [
    KategorieZvere('kamzík', pohlavi: Pohlavi.samec),
    KategorieZvere('kamzice', pohlavi: Pohlavi.samice),
    KategorieZvere('kamzíče', mlade: true),
  ],
  'Koza bezoárová': [
    KategorieZvere('kozel', pohlavi: Pohlavi.samec),
    KategorieZvere('koza', pohlavi: Pohlavi.samice),
    KategorieZvere('kůzle', mlade: true),
  ],
  'Prase divoké': [
    KategorieZvere('kňour', pohlavi: Pohlavi.samec),
    KategorieZvere('bachyně', pohlavi: Pohlavi.samice),
    KategorieZvere('lončák', mlade: true),
    KategorieZvere('sele', mlade: true),
  ],
  'Bažant obecný': [
    KategorieZvere('kohout', pohlavi: Pohlavi.samec),
    KategorieZvere('slepice', pohlavi: Pohlavi.samice),
  ],
  'Bažant královský': [
    KategorieZvere('kohout', pohlavi: Pohlavi.samec),
    KategorieZvere('slepice', pohlavi: Pohlavi.samice),
  ],
  'Krocan divoký': [KategorieZvere('krocan', pohlavi: Pohlavi.samec), KategorieZvere('krůta', pohlavi: Pohlavi.samice)],
};

/// Kategorie, které má druh (pro výběr u úlovku).
List<KategorieZvere> kategorieDruhu(String druh) => kategorieZvere[druh] ?? const [];

bool jeSparkata(String druh) => dobyLovu.any((d) => d.druh == druh && d.skupina == SkupinaZvere.sparkata);

/// Drobná zvěř: srstnatá a pernatá (jen ta smí na tržiště).
bool jeDrobna(String druh) => dobyLovu.any((d) => d.druh == druh && d.skupina != SkupinaZvere.sparkata);

/// Prase divoké se na svalovce vyšetřuje vždy, i pro vlastní spotřebu.
bool vyzadujeTrichinely(String druh) => druh == 'Prase divoké';

enum Zavaznost { info, varovani, chyba }

class Upozorneni {
  const Upozorneni(this.text, {this.zavaznost = Zavaznost.varovani});
  final String text;
  final Zavaznost zavaznost;
}

/// Upozornění k úlovku a k zamýšlenému naložení s ním.
List<Upozorneni> upozorneniUlovku(
  Ulovek u, {
  required List<Vysetreni> vysetreni,
  Plomba? plomba,
  TypNalozeni? typ,
  OdberatelVKuzi? odberatel,
  DateTime? ted,
}) {
  final vysledky = <Upozorneni>[];
  final sparkata = jeSparkata(u.druh);
  final prodej = typ == TypNalozeni.prodejVKuzi || typ == TypNalozeni.vykup;

  if (sparkata && u.plombaId == null) {
    vysledky.add(
      const Upozorneni(
        'Kus spárkaté zvěře musí být ihned po ulovení, nalezení nebo dohledávce označen plombou '
        '(§ 49 odst. 1 zákona o myslivosti).',
        zavaznost: Zavaznost.chyba,
      ),
    );
  }

  if (u.riziko) {
    vysledky.add(
      const Upozorneni(
        'Proškolená osoba zjistila riziko. Kus je nutné předložit úřednímu veterinárnímu lékaři a odstranit '
        'v asanačním podniku na náklady uživatele honitby. Do lístku o původu se uvádí „RIZIKO“.',
        zavaznost: Zavaznost.chyba,
      ),
    );
    if (typ != null && typ != TypNalozeni.likvidace) {
      vysledky.add(const Upozorneni('Kus s rizikem nelze spotřebovat ani prodat.', zavaznost: Zavaznost.chyba));
    }
  }

  if (vyzadujeTrichinely(u.druh)) {
    final ok = vysetreni.where((v) => v.ulovekId == u.id && v.vysledek == VysledekVysetreni.vyhovuje).toList();
    final spatne = vysetreni.any((v) => v.ulovekId == u.id && v.vysledek == VysledekVysetreni.nevyhovuje);
    if (spatne) {
      vysledky.add(
        const Upozorneni(
          'Vyšetření na svalovce nevyhovělo. Kus včetně kůže a ořezů se likviduje podle pokynů veterinární správy.',
          zavaznost: Zavaznost.chyba,
        ),
      );
    } else if (ok.isEmpty) {
      vysledky.add(
        Upozorneni(
          'Prase divoké se vždy vyšetřuje na svalovce, i pro vlastní spotřebu. Se zvěřinou lze nakládat až po '
          'výsledku vyšetření.',
          zavaznost: typ != null && typ != TypNalozeni.likvidace ? Zavaznost.chyba : Zavaznost.varovani,
        ),
      );
    } else if (prodej && ok.every((v) => v.metoda == MetodaVysetreni.kompresni)) {
      vysledky.add(
        const Upozorneni(
          'Pro prodej je nutné vyšetření trávicí metodou v akreditované laboratoři. Kompresní metoda stačí jen '
          'pro osobní spotřebu.',
          zavaznost: Zavaznost.chyba,
        ),
      );
    }
  }

  if (prodej && u.prohlidkaDatum == null) {
    vysledky.add(
      const Upozorneni(
        'Před prodejem musí kus prohlédnout proškolená osoba a její prohlášení musí být na lístku o původu zvěře.',
        zavaznost: Zavaznost.chyba,
      ),
    );
  }

  if (typ == TypNalozeni.prodejVKuzi && odberatel == OdberatelVKuzi.trziste && !jeDrobna(u.druh)) {
    vysledky.add(const Upozorneni('Na tržnici nebo tržiště lze dodat jen drobnou zvěř.', zavaznost: Zavaznost.chyba));
  }

  if (typ == TypNalozeni.prodejVKuzi && odberatel == OdberatelVKuzi.zarizeni) {
    vysledky.add(
      const Upozorneni(
        'Zařízení (např. restaurace) musí být registrované KVS pro zacházení se zvěřinou a být v kraji ulovení '
        'nebo v sousedním kraji.',
        zavaznost: Zavaznost.info,
      ),
    );
  }

  if (prodej && sparkata) {
    vysledky.add(
      const Upozorneni(
        'Kus se předává s plombou a lístkem o původu zvěře. Příjemce je uchovává 1 měsíc, podnikatel 6 měsíců '
        '(§ 51 odst. 2).',
        zavaznost: Zavaznost.info,
      ),
    );
  }

  if (prodej) {
    final dni = (ted ?? DateTime.now()).difference(u.datum).inDays;
    if (dni > 7) {
      vysledky.add(
        Upozorneni(
          'Od ulovení uplynulo $dni dní. Kus v kůži lze skladovat při 0–7 °C nejvýše 7 dní, při 0–1 °C nejvýše '
          '15 dní.',
          zavaznost: dni > 15 ? Zavaznost.chyba : Zavaznost.varovani,
        ),
      );
    }
  }
  return vysledky;
}
