/// Podrobnosti k druhu: rozbalený panel pod řádkem a celé období lovu.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../data/doby_lovu.dart';
import '../../data/kalendar_lovu.dart';
import '../../theme/barvy_stavu.dart';
import '../../theme/motivy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'osa_roku.dart';
import 'popisy.dart';
import 'znacky.dart';

/// Stav kategorií s termíny. Bez [cast] ukáže všechny, jinak jen zvolenou.
class StavyDruhu extends StatelessWidget {
  const StavyDruhu({super.key, required this.radek, required this.den, this.cast});

  final RadekDruhu radek;
  final DateTime den;
  final TypKategorie? cast;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final druh = radek.druh;
    final spolecny = druh.spolecnyTermin;
    final stavy = cast == null || spolecny
        ? radek.stavy
        : [
            for (final s in radek.stavy)
              if (s.typ == cast) s,
          ];
    final poznamky = {
      if (cast == TypKategorie.sele) 'První rok života, obě pohlaví.',
      if (cast == TypKategorie.loncak) 'Druhý rok života, obě pohlaví.',
      if (spolecny && cast != null && cast != TypKategorie.vse) 'Společný termín pro všechny kategorie.',
      for (final s in stavy)
        if (s.kategorie.bezDobyLovu) '${s.kategorie.nazev} se v běžné honitbě neloví.',
      for (final s in stavy)
        for (final p in s.kategorie.pravidla)
          if (p.platiK(den)) ?p.poznamka,
      if (stavy.any((s) => s.stav == StavLovu.neznamy))
        'Pro tento den nemáme ověřený termín. Zdroj: vyhláška č. 245/2002 Sb., ověřeno '
            '${formatDatum(dobyLovuOverenoK)}.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, s) in stavy.indexed)
          _RadekStavu(
            stav: s,
            typ: spolecny ? cast ?? TypKategorie.vse : s.typ,
            nazev: switch (spolecny ? cast ?? TypKategorie.vse : s.typ) {
              TypKategorie.do2let => 'Obě pohlaví',
              final typ => nazevKategorie(druh, typ),
            },
            // Dvě upozornění pod sebou ani okolí upozornění linku nepotřebují.
            linka: i > 0 && s.stav != StavLovu.konci && stavy[i - 1].stav != StavLovu.konci,
          ),
        for (final p in poznamky)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
            child: Text(p, style: Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant)),
          ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: barvy.outlineVariant)),
          ),
          child: Dotyk(
            onTap: () => ukazCeleObdobi(context, druh, den),
            child: Row(
              children: [
                Expanded(
                  child: Text('Celé období lovu', style: Rozmery.poznamka.copyWith(color: barvy.primary)),
                ),
                Icon(Lucide.chevronRight, size: Rozmery.of(context).ikona(16), color: barvy.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RadekStavu extends StatelessWidget {
  const _RadekStavu({required this.stav, required this.typ, required this.nazev, required this.linka});

  final StavKategorie stav;
  final TypKategorie typ;
  final String nazev;
  final bool linka;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final b = BarvyStavu.of(context);
    final konci = stav.stav == StavLovu.konci;
    final barva = switch (stav.stav) {
      StavLovu.konci => b.upozorneniText,
      StavLovu.mimo => b.mimo,
      StavLovu.neznamy => b.neznamy,
      StavLovu.vDobe => barvy.onSurface,
    };
    final styl = Rozmery.of(context).tabulka.copyWith(fontSize: 14, height: 20 / 14);

    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: konci ? b.upozorneniPlocha : null,
          borderRadius: konci ? Zaobleni.prvek : null,
          border: linka ? Border(top: BorderSide(color: barvy.outlineVariant)) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 2,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ZnackaKategorie(typ, barva: konci ? b.upozorneniText : null),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(nazev, style: styl.copyWith(color: barva)),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        termin(stav),
                        style: styl.copyWith(
                          color: stav.celorocne ? barvy.onSurfaceVariant : barva,
                          fontWeight: stav.celorocne ? FontWeight.w400 : FontWeight.w700,
                        ),
                      ),
                      if (!stav.vDobe && stav.zacatek != null)
                        Text(
                          'Od ${formatDatumBezRoku(stav.zacatek!)}',
                          style: Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Celá období všech kategorií druhu s ustanovením vyhlášky a výjimkami.
Future<void> ukazCeleObdobi(BuildContext context, DruhLovu druh, DateTime den) =>
    ukazPanel<void>(context, druh.nazev, (c) {
      final barvy = Theme.of(c).colorScheme;
      final tlumeny = Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant);
      // Kategorie se stejným pravidlem (prase) patří do jednoho odstavce.
      final skupiny = <DobaLovu?, List<KategorieDruhu>>{};
      for (final k in druh.kategorie) {
        (skupiny[k.pravidla.where((p) => p.platiK(den)).firstOrNull] ??= []).add(k);
      }
      final poznamky = {
        for (final p in skupiny.keys.nonNulls) ...[?p.poznamka, ?p.vyhled],
        if (druh.jePrase) 'Sele je v prvním roce života, lončák ve druhém. U obou se pohlaví eviduje zvlášť.',
        if (druh.kategorie.any((k) => k.typ == TypKategorie.do2let)) 'Zvěř do 2 let zahrnuje obě pohlaví.',
        'Termíny zahrnují první i poslední den.',
        for (final p in skupiny.keys.nonNulls)
          if (p.platiDo != null) 'Dočasné pravidlo, platí do ${formatDatum(p.platiDo!)}.',
        'Vyhláška č. 245/2002 Sb., ověřeno ${formatDatum(dobyLovuOverenoK)} na webu Ministerstva zemědělství.',
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final MapEntry(key: p, value: kategorie) in skupiny.entries)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kategorie.map((k) => nazevKategorie(druh, k.typ)).join(', '),
                    style: Rozmery.text.copyWith(color: barvy.onSurfaceVariant),
                  ),
                  Text(
                    p == null
                        ? (kategorie.first.bezDobyLovu ? 'Bez doby lovu v běžné honitbě' : 'Termín nelze ověřit')
                        : p.obdobi.any((o) => o.celorocne)
                        ? 'Celoročně'
                        : p.textObdobi,
                    style: Rozmery.polozka.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (p != null) ...[
                    if (p.ustanoveni != null) Text(p.ustanoveni!, style: tlumeny),
                    const SizedBox(height: 6),
                    OsaRoku(obdobi: p.obdobi, den: den, vDobe: p.lzeLovit(den)),
                  ],
                ],
              ),
            ),
          for (final t in poznamky)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(t, style: tlumeny),
            ),
        ],
      );
    });
