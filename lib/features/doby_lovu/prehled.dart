/// Přehled dob lovu: tabulky skupin zvěře a samostatný blok prasete divokého.
library;

import 'package:material_ui/material_ui.dart';

import '../../data/doby_lovu.dart';
import '../../data/kalendar_lovu.dart';
import '../../theme/barvy_stavu.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'detail.dart';
import 'popisy.dart';
import 'znacky.dart';

/// Co je v přehledu otevřené: celý druh, nebo jen jedna jeho kategorie.
typedef Otevreno = ({String druh, TypKategorie? cast});

/// Seznam druhů po skupinách. Klepnutí na název otevře všechny kategorie,
/// klepnutí na značku jen jednu.
class PrehledDruhu extends StatelessWidget {
  const PrehledDruhu({
    super.key,
    required this.radky,
    required this.vyber,
    required this.den,
    required this.otevreno,
    required this.klice,
    required this.klicDetailu,
    required this.onKlepnuti,
  });

  final List<RadekDruhu> radky;
  final VyberDruhu vyber;
  final DateTime den;
  final Otevreno? otevreno;

  /// Klíče dotykových ploch, aby klepnutý prvek zůstal na místě i po rozbalení.
  final GlobalKey Function(Otevreno) klice;
  final GlobalKey klicDetailu;
  final void Function(Otevreno) onKlepnuti;

  @override
  Widget build(BuildContext context) {
    // Sousední řádky se stejným uspořádáním patří do jedné tabulky. Prase má
    // vždy vlastní blok a při řazení se stěhuje jako celek.
    final bloky = <(Object, List<RadekDruhu>)>[];
    for (final r in radky) {
      final Object druhBloku = r.druh.jePrase
          ? 'prase'
          : vyber.jenCast
          ? 'filtr'
          : vyber.razeni != RazeniDruhu.vychozi
          ? 'razeni'
          : r.druh.skupina;
      if (bloky.lastOrNull?.$1 != druhBloku) bloky.add((druhBloku, []));
      bloky.last.$2.add(r);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (blok, obsah)) in bloky.indexed) ...[
          if (i > 0) const SizedBox(height: 16),
          if (blok == 'prase')
            _BlokPrasete(obsah.single, this)
          else if (blok == 'filtr')
            _TabulkaVyberu(obsah, this)
          else
            _TabulkaSkupiny(blok is SkupinaZvere ? blok : null, obsah, this),
        ],
      ],
    );
  }

  bool _jeOtevreny(RadekDruhu r) => otevreno?.druh == r.druh.klic;
}

/// Záhlaví skupiny. Výška je společná pro všechny skupiny bez ohledu na to,
/// jestli má skupina nad popisky značky pohlaví.
class ZahlaviSkupiny extends StatelessWidget {
  const ZahlaviSkupiny({super.key, required this.nazev, this.sloupce = const [], this.vpravo, this.sirkaNazvu = 1});

  final String nazev;

  /// Popisky sloupců s poměrnou šířkou a případnou značkou pohlaví.
  final List<({String text, IconData? ikona, int sirka, bool vlevo})> sloupce;
  final Widget? vpravo;
  final int sirkaNazvu;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    return Container(
      height: r.zahlavi,
      color: barvy.surfaceContainer,
      child: Row(
        children: [
          Expanded(
            flex: sirkaNazvu,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, right: 2),
              child: Semantics(
                header: true,
                child: Text(nazev, style: r.zahlaviSkupiny.copyWith(color: barvy.onSurface)),
              ),
            ),
          ),
          for (final s in sloupce)
            Expanded(
              flex: s.sirka,
              // Popisky sloupců čtečka říká u každé značky, tady by se opakovaly.
              child: ExcludeSemantics(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: s.vlevo ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  children: [
                    if (s.ikona != null) Icon(s.ikona, size: 17, color: barvy.onSurfaceVariant),
                    Text(
                      s.text,
                      textAlign: s.vlevo ? TextAlign.start : TextAlign.center,
                      style: _popisek.copyWith(color: barvy.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          if (vpravo != null) Padding(padding: const EdgeInsets.only(right: 12), child: vpravo),
        ],
      ),
    );
  }
}

const _popisek = TextStyle(fontSize: 12, height: 1.32, fontWeight: FontWeight.w700, letterSpacing: 0);

class _Linka extends StatelessWidget {
  const _Linka();

  @override
  Widget build(BuildContext context) => Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant);
}

/// Podklad a zlatá linka zvoleného prvku.
class _Zvoleny extends StatelessWidget {
  const _Zvoleny({required this.zvoleny, required this.child});

  final bool zvoleny;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!zvoleny) return child;
    final barvy = Theme.of(context).colorScheme;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: barvy.primary, width: 2)),
      ),
      child: ColoredBox(color: barvy.surfaceContainerHighest, child: child),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.radek, this.prehled);

  final RadekDruhu radek;
  final PrehledDruhu prehled;

  @override
  Widget build(BuildContext context) => Material(
    key: prehled.klicDetailu,
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 3, 4, 0),
      child: StavyDruhu(radek: radek, den: prehled.den, cast: prehled.otevreno?.cast),
    ),
  );
}

/// Jméno druhu jako tlačítko, které otevře všechny kategorie.
class _Nazev extends StatelessWidget {
  const _Nazev(this.radek, this.prehled, {this.tucne = false});

  final RadekDruhu radek;
  final PrehledDruhu prehled;
  final bool tucne;

  @override
  Widget build(BuildContext context) {
    final co = (druh: radek.druh.klic, cast: null);
    final otevreny = prehled.otevreno == co;
    return Dotyk(
      key: prehled.klice(co),
      onTap: () => prehled.onKlepnuti(co),
      popis: '${radek.druh.nazev}, všechny kategorie',
      otevreno: otevreny,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(1, 7, 3, 7),
        child: Align(
          alignment: Alignment.centerLeft,
          heightFactor: 1,
          child: Text(
            radek.druh.nazev,
            style: Rozmery.of(context).tabulka
                .copyWith(fontWeight: tucne || prehled._jeOtevreny(radek) ? FontWeight.w700 : null),
          ),
        ),
      ),
    );
  }
}

/// Značka jedné kategorie jako tlačítko.
class _Bunka extends StatelessWidget {
  const _Bunka(this.radek, this.stav, this.cast, this.prehled, {this.popisek});

  final RadekDruhu radek;
  final StavKategorie stav;

  /// Kategorie sloupce. U společného termínu se liší od kategorie pravidla.
  final TypKategorie cast;
  final PrehledDruhu prehled;

  /// Název sloupce nad značkou, když tabulka nemá záhlaví sloupců.
  final String? popisek;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final co = (druh: radek.druh.klic, cast: cast);
    final zvoleny = prehled.otevreno == co;
    return _Zvoleny(
      zvoleny: zvoleny,
      child: Dotyk(
        key: prehled.klice(co),
        onTap: () => prehled.onKlepnuti(co),
        otevreno: zvoleny,
        popis: '${radek.druh.nazev}, ${maleNaZacatku(nazevKategorie(radek.druh, cast))}, ${terminCtecka(stav)}',
        minVyska: popisek == null ? 48 : 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (popisek != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Text(popisek!, style: _popisek.copyWith(color: barvy.onSurfaceVariant)),
              ),
            Znacka(stav.stav),
            if (popisek != null) const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

const _sloupecPohlavi = {
  TypKategorie.samec: ('Samec', Lucide.mars),
  TypKategorie.samice: ('Samice', Lucide.venus),
  TypKategorie.do2let: ('Do 2 let', null),
  TypKategorie.vse: ('Stav', null),
};

/// Tabulka jedné skupiny. Bez [skupina] jde o seřazený seznam napříč skupinami.
class _TabulkaSkupiny extends StatelessWidget {
  const _TabulkaSkupiny(this.skupina, this.radky, this.prehled);

  final SkupinaZvere? skupina;
  final List<RadekDruhu> radky;
  final PrehledDruhu prehled;

  List<TypKategorie> get _sloupce => switch (skupina) {
    SkupinaZvere.srstnata => const [TypKategorie.vse],
    SkupinaZvere.pernata => const [TypKategorie.samec, TypKategorie.samice],
    _ => const [TypKategorie.samec, TypKategorie.samice, TypKategorie.do2let],
  };

  (int, int) get _sirky => switch (skupina) {
    SkupinaZvere.srstnata => (70, 30),
    SkupinaZvere.pernata => (52, 24),
    _ => (46, 18),
  };

  @override
  Widget build(BuildContext context) {
    final (sNazev, sSloupec) = _sirky;
    return LayoutBuilder(
      builder: (context, meze) {
        // Když se popisky nebo nejdelší slovo názvu nevejdou, přejde tabulka na
        // řádky s názvem druhu nahoře a popsanými značkami pod ním.
        final jednotka = meze.maxWidth / (sNazev + sSloupec * _sloupce.length);
        final vejde =
            vejdeSe(context, [for (final s in _sloupce) _sloupecPohlavi[s]!.$1], _popisek, jednotka * sSloupec - 2) &&
            vejdeSe(
              context,
              [for (final r in radky) ...r.druh.nazev.split(' ')],
              Rozmery.of(context).tabulka,
              jednotka * sNazev - 5,
            );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZahlaviSkupiny(
              nazev: skupina?.nazev ?? 'Druh',
              sirkaNazvu: sNazev,
              sloupce: [
                if (vejde)
                  for (final s in _sloupce)
                    (text: _sloupecPohlavi[s]!.$1, ikona: _sloupecPohlavi[s]!.$2, sirka: sSloupec, vlevo: false),
              ],
            ),
            for (final r in radky) ...[
              ColoredBox(
                color: prehled._jeOtevreny(r) ? BarvyStavu.of(context).otevrenyRadek : Colors.transparent,
                child: vejde
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: sNazev, child: _Nazev(r, prehled)),
                            ..._bunky(r, sSloupec, false),
                          ],
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Nazev(r, prehled, tucne: true),
                          IntrinsicHeight(
                            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: _bunky(r, 1, true)),
                          ),
                        ],
                      ),
              ),
              if (prehled._jeOtevreny(r)) _Detail(r, prehled),
              const _Linka(),
            ],
          ],
        );
      },
    );
  }

  List<Widget> _bunky(RadekDruhu r, int sirka, bool popsane) {
    String? popisek(TypKategorie t) => popsane ? _sloupecPohlavi[t]!.$1 : null;
    if (r.druh.spolecnyTermin) {
      final s = r.stavy.single;
      // Spárkatá a pernatá má značku v každém sloupci, vždy z téhož pravidla.
      // Srstnatá zvěř se na pohlaví nedělí, stačí jedna přes celou šířku.
      if (r.druh.skupina == SkupinaZvere.srstnata) {
        return [
          Expanded(
            flex: sirka * _sloupce.length,
            child: _Bunka(r, s, TypKategorie.vse, prehled, popisek: popisek(TypKategorie.vse)),
          ),
        ];
      }
      return [
        for (final t in _sloupce)
          Expanded(
            flex: sirka,
            child: t == TypKategorie.do2let && r.druh.skupina == SkupinaZvere.pernata
                ? _nepouziva(r)
                : _Bunka(r, s, t, prehled, popisek: popisek(t)),
          ),
      ];
    }
    return [
      for (final t in _sloupce)
        Expanded(
          flex: sirka,
          child: switch (r.stavy.where((s) => s.typ == t).firstOrNull) {
            final s? => _Bunka(r, s, t, prehled, popisek: popisek(t)),
            null => _nepouziva(r),
          },
        ),
    ];
  }

  /// Klepnutí na prázdnou kategorii otevře celý druh, stejně jako volná plocha řádku.
  Widget _nepouziva(RadekDruhu r) => Semantics(
    label: '${r.druh.nazev}, do 2 let, kategorie se nepoužívá',
    child: InkWell(
      excludeFromSemantics: true,
      canRequestFocus: false,
      onTap: () => prehled.onKlepnuti((druh: r.druh.klic, cast: null)),
      child: const Center(child: Znacka(null)),
    ),
  );
}

/// Výsledek filtru podle kategorie nebo stavu: jen vyhovující kategorie.
class _TabulkaVyberu extends StatelessWidget {
  const _TabulkaVyberu(this.radky, this.prehled);

  final List<RadekDruhu> radky;
  final PrehledDruhu prehled;

  /// Kategorie sloupce, pod kterou se ukáže společný termín druhu.
  TypKategorie _cast(StavKategorie s) => s.typ != TypKategorie.vse
      ? s.typ
      : switch (prehled.vyber.kategorie) {
          FiltrKategorie.samci => TypKategorie.samec,
          FiltrKategorie.samice => TypKategorie.samice,
          FiltrKategorie.do2let => TypKategorie.do2let,
          _ => TypKategorie.vse,
        };

  String _nazev(DruhLovu d, StavKategorie s) {
    if (d.skupina == SkupinaZvere.sparkata || s.typ == TypKategorie.vse) {
      return switch (_cast(s)) {
        TypKategorie.samec => 'Samec',
        TypKategorie.samice => 'Samice',
        TypKategorie.do2let => 'Do 2 let',
        _ => 'Všechny',
      };
    }
    return s.kategorie.nazev;
  }

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, meze) {
        final sirka = meze.maxWidth;
        final vejde =
            vejdeSe(context, const ['Kategorie'], _popisek, sirka * .36 - 4) &&
            vejdeSe(
              context,
              [for (final r in radky) ...r.druh.nazev.split(' ')],
              Rozmery.of(context).tabulka,
              sirka * .42 - 5,
            );
        Widget kategorie(RadekDruhu r) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, s) in r.vyhovuje.indexed) ...[
              if (i > 0) const _Linka(),
              () {
                final co = (druh: r.druh.klic, cast: _cast(s));
                final zvoleny = prehled.otevreno == co;
                return _Zvoleny(
                  zvoleny: zvoleny,
                  child: Dotyk(
                    key: prehled.klice(co),
                    onTap: () => prehled.onKlepnuti(co),
                    otevreno: zvoleny,
                    popis: '${r.druh.nazev}, ${maleNaZacatku(nazevKategorie(r.druh, _cast(s)))}, ${terminCtecka(s)}',
                    child: Row(
                      children: [
                        Expanded(
                          flex: vejde ? 36 : 78,
                          child: Text(
                            _nazev(r.druh, s),
                            style: Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant),
                          ),
                        ),
                        Expanded(flex: 22, child: Center(child: Znacka(s.stav))),
                      ],
                    ),
                  ),
                );
              }(),
            ],
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ZahlaviSkupiny(
              nazev: 'Druh',
              sirkaNazvu: vejde ? 42 : 78,
              sloupce: [
                if (vejde) (text: 'Kategorie', ikona: null, sirka: 36, vlevo: true),
                (text: 'Stav', ikona: null, sirka: 22, vlevo: false),
              ],
            ),
            for (final r in radky) ...[
              ColoredBox(
                color: prehled._jeOtevreny(r) ? BarvyStavu.of(context).otevrenyRadek : Colors.transparent,
                child: vejde
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 42, child: _Nazev(r, prehled)),
                            Expanded(flex: 58, child: kategorie(r)),
                          ],
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [_Nazev(r, prehled, tucne: true), kategorie(r)],
                      ),
              ),
              if (prehled._jeOtevreny(r)) _Detail(r, prehled),
              const _Linka(),
            ],
          ],
        );
      },
    );
  }
}

/// Prase divoké: čtyři stejně široké sloupce s vlastním stavem. Když se názvy
/// po zvětšení písma nevejdou vedle sebe, přejdou do mřížky 2 × 2.
class _BlokPrasete extends StatelessWidget {
  const _BlokPrasete(this.radek, this.prehled);

  final RadekDruhu radek;
  final PrehledDruhu prehled;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    final nazev = _popisek.copyWith(fontSize: r.uzke ? 12 : 13, height: 1.35);
    final cely = (druh: radek.druh.klic, cast: null);
    final stavy = radek.vyhovuje;

    Widget bunka(StavKategorie s) {
      final co = (druh: radek.druh.klic, cast: s.typ);
      final zvoleny = prehled.otevreno == co;
      return Expanded(
        child: _Zvoleny(
          zvoleny: zvoleny,
          child: Dotyk(
            key: prehled.klice(co),
            onTap: () => prehled.onKlepnuti(co),
            otevreno: zvoleny,
            popis: '${radek.druh.nazev}, ${maleNaZacatku(s.kategorie.nazev)}, ${terminCtecka(s)}',
            minVyska: 78,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    s.kategorie.nazev,
                    textAlign: TextAlign.center,
                    style: nazev.copyWith(color: zvoleny ? barvy.onSurface : barvy.onSurfaceVariant),
                  ),
                  const SizedBox(height: 7),
                  Znacka(s.stav, velikost: 22),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget rada(List<StavKategorie> cast) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in cast.indexed) ...[
            if (i > 0) VerticalDivider(width: 1, indent: 13, endIndent: 13, color: barvy.outlineVariant),
            bunka(s),
          ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, meze) {
        final vRade = vejdeSe(
          context,
          [for (final s in stavy) s.kategorie.nazev],
          nazev,
          meze.maxWidth / stavy.length - 4,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Dotyk(
              key: prehled.klice(cely),
              onTap: () => prehled.onKlepnuti(cely),
              otevreno: prehled.otevreno == cely,
              popis: '${radek.druh.nazev}, všechny kategorie',
              child: ZahlaviSkupiny(
                nazev: radek.druh.nazev,
                vpravo: Icon(
                  prehled.otevreno == cely ? Lucide.chevronUp : Lucide.chevronDown,
                  size: r.ikona(16),
                  color: barvy.primary,
                ),
              ),
            ),
            if (vRade)
              rada(stavy)
            else ...[
              rada(stavy.take(2).toList()),
              if (stavy.length > 2) ...[const _Linka(), rada(stavy.skip(2).toList())],
            ],
            if (prehled._jeOtevreny(radek)) _Detail(radek, prehled),
            const _Linka(),
          ],
        );
      },
    );
  }
}
