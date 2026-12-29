/// Stavové značky, věkové štítky a legenda dob lovu.
library;

import 'package:material_ui/material_ui.dart';

import '../../data/kalendar_lovu.dart';
import '../../theme/barvy_stavu.dart';
import '../../theme/motivy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';

/// Značka stavu: ✓, ✓ !, × nebo ?. Null znamená nepoužívanou kategorii (—).
///
/// Vykřičník visí vpravo od fajfky, takže fajfky zůstanou ve sloupci pod sebou.
/// S [vRadku] se počítá do šířky (filtry, legenda).
class Znacka extends StatelessWidget {
  const Znacka(this.stav, {super.key, this.velikost = 20, this.vRadku = false});

  final StavLovu? stav;
  final double velikost;
  final bool vRadku;

  @override
  Widget build(BuildContext context) {
    final b = BarvyStavu.of(context);
    final v = Rozmery.of(context).ikona(velikost);
    if (stav == StavLovu.neznamy) {
      return SizedBox(
        height: v,
        child: Center(
          widthFactor: 1,
          child: Text(
            '?',
            textScaler: TextScaler.noScaling,
            style: TextStyle(fontSize: v, height: 1, fontWeight: FontWeight.w700, color: b.neznamy),
          ),
        ),
      );
    }
    final ikona = switch (stav) {
      StavLovu.mimo => Icon(Lucide.x, size: v, color: b.mimo),
      null => Icon(Lucide.minus, size: v, color: b.neznamy),
      _ => Icon(Lucide.check, size: v, color: b.vDobe),
    };
    if (stav != StavLovu.konci) return ikona;
    final vykricnik = Text(
      '!',
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: v * .95, height: 1, fontWeight: FontWeight.w700, color: b.konci),
    );
    if (vRadku) return Row(mainAxisSize: MainAxisSize.min, children: [ikona, vykricnik]);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ikona,
        Positioned(left: v + 2, top: 0, child: vykricnik),
      ],
    );
  }
}

/// Značka kategorie: symbol pohlaví, nebo věkový štítek.
class ZnackaKategorie extends StatelessWidget {
  const ZnackaKategorie(this.typ, {super.key, this.barva});

  final TypKategorie typ;
  final Color? barva;

  @override
  Widget build(BuildContext context) {
    final b = barva ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final v = Rozmery.of(context).ikona(20);
    return switch (typ) {
      TypKategorie.samec => Icon(Lucide.mars, size: v, color: b),
      TypKategorie.samice => Icon(Lucide.venus, size: v, color: b),
      TypKategorie.vse => Icon(Lucide.layers, size: v, color: b),
      TypKategorie.do2let => const _Stitek('Do 2 let'),
      TypKategorie.sele => const _Stitek('1. rok'),
      TypKategorie.loncak => const _Stitek('2. rok'),
    };
  }
}

class _Stitek extends StatelessWidget {
  const _Stitek(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(color: barvy.outline),
        borderRadius: Zaobleni.stitek,
      ),
      child: Text(
        text,
        style: Rozmery.poznamka.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: barvy.onSurface),
      ),
    );
  }
}

/// Význam značek. Jediné místo, odkud texty berou rozbalená legenda i nápověda.
const legendaZnacek = <({StavLovu? stav, String titulek, String vysvetleni})>[
  (
    stav: StavLovu.vDobe,
    titulek: 'V době lovu',
    vysvetleni: 'Do konce zbývá více než 10 dní nebo je doba lovu celoroční.',
  ),
  (
    stav: StavLovu.konci,
    titulek: 'Doba lovu brzy končí',
    vysvetleni: 'Zbývá nejvýše 10 dní. Vykřičník se zobrazuje i v poslední den lovu.',
  ),
  (
    stav: StavLovu.mimo,
    titulek: 'Mimo dobu lovu',
    vysvetleni: 'V detailu najdete začátek dalšího období, pokud je známý.',
  ),
  (
    stav: StavLovu.neznamy,
    titulek: 'Termín nelze ověřit',
    vysvetleni: 'Pro vybrané místo nebo datum chybí spolehlivý údaj.',
  ),
  (stav: null, titulek: 'Kategorie se nepoužívá', vysvetleni: 'Například u bažanta se sloupec „Do 2 let“ nevyplňuje.'),
];

/// Pět řádků legendy a nápověda ke klepnutí.
class Legenda extends StatelessWidget {
  const Legenda({super.key, this.okraj = 14});

  /// Odsazení řádků od krajů panelu.
  final double okraj;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    final sloupec = r.ikona(20) + 12;
    final tlumeny = Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant);
    final silny = TextStyle(color: barvy.onSurface, fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, z) in legendaZnacek.indexed)
          MergeSemantics(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: okraj),
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: i == 0
                  ? null
                  : BoxDecoration(
                      border: Border(top: BorderSide(color: barvy.outlineVariant)),
                    ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: sloupec,
                    child: Center(child: Znacka(z.stav, vRadku: true)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          z.titulek,
                          style: Rozmery.text.copyWith(
                            fontSize: 14,
                            height: 20 / 14,
                            fontWeight: FontWeight.w700,
                            color: barvy.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(z.vysvetleni, style: tlumeny),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        Container(
          color: barvy.surfaceContainerHighest.withValues(alpha: .6),
          padding: EdgeInsets.symmetric(horizontal: okraj == 0 ? 8 : okraj, vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: sloupec,
                child: Icon(Lucide.pointer, size: r.ikona(19), color: barvy.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Klepnutím na '),
                      TextSpan(text: 'značku', style: silny),
                      const TextSpan(text: ' zjistíte přesný termín. Klepnutím na '),
                      TextSpan(text: 'název druhu', style: silny),
                      const TextSpan(text: ' zobrazíte všechny kategorie.'),
                    ],
                  ),
                  style: tlumeny,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
