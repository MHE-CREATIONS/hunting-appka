/// Plán lovu a jeho plnění. Zdroje (ověřeno 26. 12. 2026):
///  - zákon č. 449/2001 Sb., o myslivosti, § 36, § 37 a § 64 (znění od 1. 1. 2026),
///  - vyhláška č. 553/2004 Sb., § 2 (období plánu), § 4 (věkové třídy)
///    a příloha 1 (tiskopis Mysl 1: lončák samec je kňour I. třídy, lončák
///    samice se uvádí mezi bachyněmi).
/// Výpočet je pomůcka, rozhoduje odsouhlasený plán a znění předpisů.
library;

import 'databaze.dart';
import 'doby_lovu.dart';
import 'typy.dart';
import 'zverina.dart';

/// Řádek plánu u jednoho druhu. [klic] se ukládá do databáze, proto se
/// existující klíče nesmějí přejmenovat.
class PolozkaPlanu {
  const PolozkaPlanu(this.klic, this.nazev, {this.upresneni, this.pohlavi, this.mlade = false, this.popisek});

  final String klic;
  final String nazev;

  /// Věk u věkové třídy, např. „5–8 let“.
  final String? upresneni;

  /// Pohlaví a mládě se ukazují ikonou, slovní [nazev] je jen pro čtečku.
  final Pohlavi? pohlavi;
  final bool mlade;

  /// Text vedle ikony, když sama ikona nestačí (věková třída).
  final String? popisek;
}

const _celkem = 'celkem';
const _samice = 'samice';
const _mlade = 'mlade';
const _samec = 'samec';

/// Název kategorie úlovku (ne klíč řádku plánu).
const _loncak = 'lončák';

/// Věkové třídy samců spárkaté zvěře podle § 4 vyhlášky č. 553/2004 Sb.
/// U prasete divokého je I. třída lončák.
Map<int, String> vekoveTridy(String druh) => switch (druh) {
  'Jelen evropský' || 'Sika japonský a Dybowského' => const {1: '1–4 roky', 2: '5–8 let', 3: '9 let a více'},
  'Daněk skvrnitý' || 'Muflon' || 'Jelenec běloocasý' => const {1: '1–3 roky', 2: '4–6 let', 3: '7 let a více'},
  'Srnec obecný' => const {1: '10 měsíců – 2 roky', 2: '3–4 roky', 3: '5 let a více'},
  'Kamzík horský' => const {1: '1–3 roky', 2: '4–7 let', 3: '8 let a více'},
  'Prase divoké' => const {1: '1–2 roky (lončák)', 2: '3–4 roky', 3: '5 let a více'},
  _ => const {},
};

String rimsky(int trida) => const ['', 'I', 'II', 'III'][trida];

/// Volba věku u úlovku. Do databáze se ukládá [kategorie] a [trida].
class VekovaKategorie {
  const VekovaKategorie(this.kategorie, {required this.popisek, this.trida, this.upresneni, this.mlade = false});

  final String kategorie;
  final int? trida;
  final String popisek;
  final String? upresneni;

  /// Mládě se ukazuje ikonou.
  final bool mlade;
}

/// Věkové kategorie pro druh a pohlaví, od nejmladší. Samci spárkaté zvěře
/// mají třídy podle vyhlášky, samice jen mládě a dospělou (u prasete i
/// lončáka). Prázdný seznam = věk se u druhu nebo bez pohlaví nezadává.
List<VekovaKategorie> vekoveKategorie(String druh, Pohlavi? pohlavi) {
  final kategorie = kategorieDruhu(druh);
  if (pohlavi == null || pohlavi == Pohlavi.neurceno || !kategorie.any((k) => k.mlade)) return const [];
  final dospely = kategorie.firstWhere((k) => k.pohlavi == pohlavi).nazev;
  final tridy = vekoveTridy(druh);
  return [
    for (final k in kategorie.where((k) => k.mlade && k.nazev != _loncak))
      VekovaKategorie(k.nazev, popisek: k.nazev, mlade: true),
    if (pohlavi == Pohlavi.samec && tridy.isNotEmpty)
      for (final t in tridy.entries)
        VekovaKategorie(
          druh == 'Prase divoké' && t.key == 1 ? _loncak : dospely,
          trida: t.key,
          popisek: '${rimsky(t.key)}. třída',
          upresneni: t.value,
        )
    else ...[
      if (kategorie.any((k) => k.nazev == _loncak))
        const VekovaKategorie(_loncak, popisek: 'lončák', upresneni: '1–2 roky'),
      VekovaKategorie(dospely, popisek: pohlavi == Pohlavi.samec ? 'dospělý' : 'dospělá'),
    ],
  ];
}

/// Volba věku, která odpovídá uloženému úlovku. Null = chybí nebo nesedí.
VekovaKategorie? vekUlovku(Ulovek u, Pohlavi? pohlavi) => vekoveKategorie(
  u.druh,
  pohlavi,
).where((v) => v.kategorie == u.kategorie && (v.trida == u.vekovaTrida || v.kategorie == _loncak)).firstOrNull;

/// Řádky plánu pro druh, ve stejném členění jako tiskopis plánu.
List<PolozkaPlanu> polozkyPlanu(String druh) {
  final kategorie = kategorieDruhu(druh);
  if (kategorie.isEmpty) return const [PolozkaPlanu(_celkem, 'Celkem')];
  final tridy = vekoveTridy(druh);
  String velke(String s) => s[0].toUpperCase() + s.substring(1);
  return [
    for (final k in kategorie)
      // Lončák nemá v plánu vlastní řádek, dělí se podle pohlaví.
      if (k.nazev != _loncak)
        if (k.pohlavi == Pohlavi.samec && tridy.isNotEmpty)
          for (final t in tridy.entries)
            PolozkaPlanu(
              '$_samec${t.key}',
              '${velke(k.nazev)} ${rimsky(t.key)}. třída',
              upresneni: t.value,
              pohlavi: k.pohlavi,
              popisek: '${rimsky(t.key)}. třída',
            )
        else
          PolozkaPlanu(
            _klicKategorie(k),
            velke(k.nazev),
            pohlavi: k.pohlavi,
            mlade: k.mlade,
            upresneni: k.nazev == 'bachyně' ? 'včetně lončáků' : null,
          ),
  ];
}

String _klicKategorie(KategorieZvere k) => switch (k) {
  KategorieZvere(mlade: true) => _mlade,
  KategorieZvere(pohlavi: Pohlavi.samec) => _samec,
  _ => _samice,
};

/// Do kterého řádku plánu kus patří. Null = nejde určit (chybí pohlaví
/// nebo věková třída), kus se pak počítá jen do součtu druhu.
String? klicKusu(Ulovek u) {
  final kategorie = kategorieDruhu(u.druh);
  if (kategorie.isEmpty) return _celkem;
  final k = kategorie.where((k) => k.nazev == u.kategorie).firstOrNull;
  final loncak = k?.nazev == _loncak;
  if (k != null && k.mlade && !loncak) return _klicKategorie(k);
  final pohlavi = k?.pohlavi ?? u.pohlavi;
  if (pohlavi == Pohlavi.neurceno) return null;
  if (pohlavi == Pohlavi.samice) return _samice;
  if (loncak) return '${_samec}1';
  final tridy = vekoveTridy(u.druh);
  if (tridy.isEmpty) return _samec;
  return tridy.containsKey(u.vekovaTrida) ? '$_samec${u.vekovaTrida}' : null;
}

/// Plán se dělá na hospodářský rok 1. 4. – 31. 3., jen pro sele a lončáka
/// prasete divokého a pro krocana divokého platí 25. 4. – 24. 4. (§ 2).
bool _posunuteObdobi(Ulovek u) =>
    u.druh == 'Krocan divoký' ||
    (u.druh == 'Prase divoké' && (u.kategorie == _loncak || klicKusu(u) == _mlade || klicKusu(u) == '${_samec}1'));

int _sezona(DateTime d, int zacatek) => d.month * 100 + d.day >= zacatek ? d.year : d.year - 1;

/// Rok, ve kterém začíná hospodářský rok zahrnující den [d].
int sezonaDne(DateTime d) => _sezona(d, 401);

/// Do kterého roku plánu se kus počítá.
int sezonaKusu(Ulovek u) => _sezona(u.datum, _posunuteObdobi(u) ? 425 : 401);

/// Zápis hospodářského roku, např. 2026/27.
String nazevSezony(int rok) => '$rok/${((rok + 1) % 100).toString().padLeft(2, '0')}';

/// Kolik dní zbývá do konce hospodářského roku (31. 3. včetně dneška).
/// Null, když rok neběží.
int? zbyvaDni(int sezona, DateTime ted) {
  if (sezonaDne(ted) != sezona) return null;
  return DateTime.utc(sezona + 1, 4, 1).difference(DateTime.utc(ted.year, ted.month, ted.day)).inDays;
}

class PlneniPolozky {
  const PlneniPolozky(this.polozka, {required this.plan, required this.uloveno});
  final PolozkaPlanu polozka;
  final int plan;
  final int uloveno;
}

class PlneniDruhu {
  const PlneniDruhu({
    required this.druh,
    required this.polozky,
    required this.nezarazeno,
    required this.nalezeno,
    required this.dohledano,
  });

  final String druh;
  final List<PlneniPolozky> polozky;

  /// Kusy, u kterých chybí pohlaví nebo věková třída.
  final List<Ulovek> nezarazeno;
  final int nalezeno;
  final int dohledano;

  int get plan => polozky.fold(0, (s, p) => s + p.plan);
  int get uloveno => polozky.fold(nezarazeno.length, (s, p) => s + p.uloveno);
  SkupinaZvere? get skupina => dobyLovu.where((d) => d.druh == druh).firstOrNull?.skupina;
}

/// Plnění plánu jedné honitby v jednom hospodářském roce. Obsahuje druhy
/// s plánem i druhy, které se ulovily bez plánu ([PlneniDruhu.plan] == 0).
///
/// Počítají se všechny zapsané kusy včetně dohledaných a nalezených
/// uhynulých (§ 37 zákona o myslivosti).
List<PlneniDruhu> plneniPlanu({
  required int honitbaId,
  required int sezona,
  required List<PolozkaPlanuLovu> plan,
  required List<Ulovek> ulovky,
}) {
  final radky = plan.where((p) => p.honitbaId == honitbaId && p.sezona == sezona && p.kusu > 0).toList();
  final kusy = ulovky.where((u) => u.honitbaId == honitbaId && sezonaKusu(u) == sezona).toList();
  final druhy = druhyZvere.where((d) => radky.any((r) => r.druh == d) || kusy.any((u) => u.druh == d));
  return [
    for (final druh in druhy)
      () {
        final jeho = kusy.where((u) => u.druh == druh).toList();
        return PlneniDruhu(
          druh: druh,
          polozky: [
            for (final p in polozkyPlanu(druh))
              PlneniPolozky(
                p,
                plan: radky.where((r) => r.druh == druh && r.polozka == p.klic).firstOrNull?.kusu ?? 0,
                uloveno: jeho.where((u) => klicKusu(u) == p.klic).length,
              ),
          ],
          nezarazeno: jeho.where((u) => klicKusu(u) == null).toList(),
          nalezeno: jeho.where((u) => u.zpusob == ZpusobUlovku.nalezeny).length,
          dohledano: jeho.where((u) => u.zpusob == ZpusobUlovku.dohledavka).length,
        );
      }(),
  ];
}
