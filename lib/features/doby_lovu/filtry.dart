/// Ovládání nad seznamem druhů: rychlé filtry, výběr skupiny a panel
/// „Řadit a filtrovat“.
library;

import 'package:material_ui/material_ui.dart';

import '../../data/doby_lovu.dart';
import '../../data/kalendar_lovu.dart';
import '../../theme/motivy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'znacky.dart';

const _stavFiltru = {
  FiltrStavu.vDobe: StavLovu.vDobe,
  FiltrStavu.konci: StavLovu.konci,
  FiltrStavu.mimo: StavLovu.mimo,
};

/// Vše, V době, Do 10 dnů, Mimo. Když se nevejdou do řady, jsou ve dvou.
class RychleFiltry extends StatelessWidget {
  const RychleFiltry({super.key, required this.vybrany, required this.onZmena});

  final FiltrStavu vybrany;
  final ValueChanged<FiltrStavu> onZmena;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    final styl = Rozmery.poznamka.copyWith(fontSize: r.uzke ? 12 : 13);
    final skaler = MediaQuery.textScalerOf(context);
    final plny = DefaultTextStyle.of(context).style.merge(styl).copyWith(fontWeight: FontWeight.w700);

    /// Šířka tlačítka s tučným textem, aby se výběrem neměnilo rozložení.
    double sirka(FiltrStavu f) {
      final stav = _stavFiltru[f];
      final znacka = stav == null ? 0 : r.ikona(16) + (stav == StavLovu.konci ? 6 * r.pismo : 0) + 3;
      return sirkaTextu(f.kratce, plny, skaler) + znacka + 8;
    }

    Widget tlacitko(FiltrStavu f) {
      final zvoleny = f == vybrany;
      return Dotyk(
        onTap: () => onZmena(f),
        vybrano: zvoleny,
        popis: f.nazev,
        rohy: Zaobleni.prvek,
        barva: zvoleny ? barvy.surfaceContainerHighest : barvy.surfaceContainerLow,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: zvoleny ? Border(bottom: BorderSide(color: barvy.primary, width: 2)) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_stavFiltru[f] case final stav?) ...[
                Znacka(stav, velikost: 16, vRadku: true),
                const SizedBox(width: 3),
              ],
              Flexible(
                child: Text(
                  f.kratce,
                  style: styl.copyWith(
                    color: zvoleny ? barvy.onSurface : barvy.onSurfaceVariant,
                    fontWeight: zvoleny ? FontWeight.w700 : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget rada(List<FiltrStavu> filtry, bool podleObsahu) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, f) in filtry.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(flex: podleObsahu ? sirka(f).clamp(48, 400).ceil() : 1, child: tlacitko(f)),
          ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, meze) {
        final celkem = FiltrStavu.values.fold(12.0, (s, f) => s + sirka(f).clamp(48, 400));
        if (celkem <= meze.maxWidth) return rada(FiltrStavu.values, true);
        return Column(
          children: [
            rada(FiltrStavu.values.sublist(0, 2), false),
            const SizedBox(height: 4),
            rada(FiltrStavu.values.sublist(2), false),
          ],
        );
      },
    );
  }
}

String nazevSkupiny(SkupinaZvere? s) => s?.nazev ?? 'Všechny druhy';

/// Výběr skupiny zvěře. Vrací funkci, aby šlo odlišit „všechny“ od zavření.
Future<SkupinaZvere? Function()?> vyberSkupinu(BuildContext context, SkupinaZvere? vybrana) =>
    ukazPanel(context, 'Skupina zvěře', (c) {
      final barvy = Theme.of(c).colorScheme;
      return Column(
        children: [
          for (final s in [null, ...SkupinaZvere.values])
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: barvy.outlineVariant)),
              ),
              child: Dotyk(
                minVyska: 52,
                vybrano: s == vybrana,
                onTap: () => Navigator.of(c).pop(() => s),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        nazevSkupiny(s),
                        style: Rozmery.text.copyWith(color: s == vybrana ? barvy.primary : null),
                      ),
                    ),
                    if (s == vybrana) Icon(Lucide.check, size: 20, color: barvy.primary),
                  ],
                ),
              ),
            ),
        ],
      );
    });

/// Panel se všemi volbami. Vrací nový výběr, hledaný text ponechá.
Future<VyberDruhu?> ukazFiltry(BuildContext context, VyberDruhu vyber) =>
    ukazPanel<VyberDruhu>(context, 'Řadit a filtrovat', (_) => _Filtry(vyber));

class _Filtry extends StatefulWidget {
  const _Filtry(this.vychozi);

  final VyberDruhu vychozi;

  @override
  State<_Filtry> createState() => _FiltryState();
}

class _FiltryState extends State<_Filtry> {
  late VyberDruhu _v = widget.vychozi;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final tlumeny = Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant);

    Widget volba<T>(String popis, T hodnota, List<T> moznosti, String Function(T) nazev, void Function(T) zmena) =>
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: DropdownButtonFormField<T>(
            initialValue: hodnota,
            isExpanded: true,
            itemHeight: null,
            decoration: InputDecoration(
              labelText: popis,
              fillColor: barvy.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: [
              for (final m in moznosti)
                DropdownMenuItem(
                  value: m,
                  child: Text(nazev(m), style: Rozmery.polozka.copyWith(color: barvy.onSurface)),
                ),
            ],
            onChanged: (m) => setState(() => zmena(m as T)),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        volba('Řazení', _v.razeni, RazeniDruhu.values, (r) => r.nazev, (r) => _v = _v.zmen(razeni: r)),
        volba<SkupinaZvere?>(
          'Skupina zvěře',
          _v.skupina,
          [null, ...SkupinaZvere.values],
          nazevSkupiny,
          (s) => _v = _v.zmen(skupina: () => s),
        ),
        volba('Kategorie', _v.kategorie, FiltrKategorie.values, (k) => k.nazev, (k) => _v = _v.zmen(kategorie: k)),
        volba('Stav', _v.stav, FiltrStavu.values, (s) => s.nazev, (s) => _v = _v.zmen(stav: s)),
        const SizedBox(height: 10),
        Text('Při kombinaci filtrů musí podmínky splnit stejná kategorie.', style: tlumeny),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => Navigator.of(context).pop(_v), child: const Text('Zobrazit výsledky')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(const VyberDruhu()),
          child: const Text('Zrušit všechny filtry'),
        ),
      ],
    );
  }
}
