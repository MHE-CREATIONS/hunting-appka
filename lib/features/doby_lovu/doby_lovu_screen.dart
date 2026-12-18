import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/doby_lovu.dart';
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';

final _datum = DateFormat('d. M.', 'cs');

String formatDatum(DateTime d) => _datum.format(d);

/// Text bez háčků a čárek, malými písmeny (pro hledání).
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

/// Pravidla seskupená po druzích, v pořadí tabulky.
Map<String, List<DobaLovu>> poDruzich(Iterable<DobaLovu> pravidla) {
  final m = <String, List<DobaLovu>>{};
  for (final p in pravidla) {
    (m[p.druh] ??= []).add(p);
  }
  return m;
}

/// Doby lovu: výchozí pohled „co lze lovit dnes“, přepnutí na celý přehled,
/// hledání podle druhu.
class DobyLovuScreen extends StatefulWidget {
  const DobyLovuScreen({super.key, this.den});

  /// Pro testy, jinak dnešek.
  final DateTime? den;

  @override
  State<DobyLovuScreen> createState() => _DobyLovuScreenState();
}

class _DobyLovuScreenState extends State<DobyLovuScreen> {
  bool _prehled = false;
  String _hledat = '';
  final _pole = TextEditingController();

  @override
  void dispose() {
    _pole.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final den = widget.den ?? DateTime.now();
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final dotaz = bezDiakritiky(_hledat.trim());
    bool odpovida(DobaLovu p) => dotaz.isEmpty || bezDiakritiky('${p.druh} ${p.kategorie ?? ''}').contains(dotaz);

    // Při hledání ukážeme vždy celý přehled, ať je vidět i to, co se teď lovit nesmí.
    final prehled = _prehled || dotaz.isNotEmpty;
    final pravidla = (prehled ? pravidlaK(den) : lzeLovitDnes(den)).where(odpovida).toList();
    final brzy = prehled ? const <(DobaLovu, DateTime)>[] : brzyZacina(den).where((x) => odpovida(x.$1)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doby lovu'),
        actions: const [
          InfoTlacitko(
            nadpis: 'Výjimky a zdroj',
            texty: [
              ...vyjimkyDobLovu,
              '$zdrojDobLovu Přehled slouží pro orientaci. Rozhoduje znění předpisů a pokyny uživatele honitby.',
            ],
          ),
        ],
      ),
      body: ListView(
        padding: Mezery.obrazovka,
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Hledat druh (srnec, liška…)',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _hledat.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Vymazat',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() {
                        _pole.clear();
                        _hledat = '';
                      }),
                    ),
            ),
            controller: _pole,
            onChanged: (v) => setState(() => _hledat = v),
          ),
          const SizedBox(height: 12),
          if (dotaz.isEmpty)
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Dnes'), icon: Icon(Icons.today_outlined)),
                ButtonSegment(value: true, label: Text('Celý rok'), icon: Icon(Icons.list_alt)),
              ],
              selected: {_prehled},
              onSelectionChanged: (v) => setState(() => _prehled = v.first),
              style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 48))),
            ),
          if (!prehled)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                '${DateFormat('EEEE d. M.', 'cs').format(den)} · běžná honitba',
                style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
              ),
            ),
          for (final s in SkupinaZvere.values)
            if (poDruzich(pravidla.where((p) => p.skupina == s)) case final druhy when druhy.isNotEmpty) ...[
              NadpisSekce(s.nazev),
              SkupinaKarta(
                children: [
                  for (final MapEntry(key: druh, value: seznam) in druhy.entries)
                    DruhRadek(druh: druh, pravidla: seznam, den: den, prehled: prehled),
                ],
              ),
            ],
          if (pravidla.isEmpty) const PrazdnyStav(ikona: Icons.search_off, text: 'Nic neodpovídá hledání.'),
          if (brzy.isNotEmpty) ...[
            const NadpisSekce('Brzy začíná'),
            SkupinaKarta(
              children: [
                for (final (p, od) in brzy)
                  ListTile(
                    leading: IkonaDruhu(p.druh),
                    title: Text(p.druh),
                    subtitle: p.kategorie == null ? null : Text(p.kategorie!),
                    trailing: Stitek('od ${formatDatum(od)}', barva: barvy.primary),
                  ),
              ],
            ),
          ],
          const SizedBox(height: Mezery.stredni),
          const LegendaKategorii(),
        ],
      ),
    );
  }
}

/// Jeden druh: ikona, název a kategorie jako štítky s ikonou pohlaví.
class DruhRadek extends StatelessWidget {
  const DruhRadek({super.key, required this.druh, required this.pravidla, required this.den, this.prehled = false});

  final String druh;
  final List<DobaLovu> pravidla;
  final DateTime den;
  final bool prehled;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lzeNeco = pravidla.any((p) => p.lzeLovit(den));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IkonaDruhu(
            druh,
            velikost: 32,
            barva: lzeNeco ? null : Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(druh, style: text.titleMedium),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final p in pravidla) _KategorieStitek(p, den: den, prehled: prehled)],
                ),
                for (final p in pravidla)
                  if (p.poznamka != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        p.poznamka!,
                        style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KategorieStitek extends StatelessWidget {
  const _KategorieStitek(this.p, {required this.den, required this.prehled});

  final DobaLovu p;
  final DateTime den;
  final bool prehled;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final obdobi = p.obdobiK(den);
    final lze = obdobi != null && p.platiK(den);
    final kat = p.kategorieLovu;
    final String doba;
    if (prehled) {
      doba = p.textObdobi;
    } else if (obdobi == null || obdobi.celorocne) {
      doba = 'celoročně';
    } else {
      doba = 'do ${formatDatum(obdobi.konecPro(den))}';
    }
    final bezIkony = kat == KategorieLovu.vse;
    final popis = [
      if (bezIkony && p.kategorie != null && p.kategorie != 'všechny kategorie') p.kategorie!,
      doba,
    ].join(' · ');
    return Tooltip(
      message: [p.kategorie ?? p.druh, p.textObdobi, if (p.ustanoveni != null) p.ustanoveni!].join(' · '),
      child: Stitek(popis, ikona: bezIkony ? null : kat.ikona, barva: lze ? barvy.primary : barvy.onSurfaceVariant),
    );
  }
}

/// Vysvětlivky k ikonám kategorií.
class LegendaKategorii extends StatelessWidget {
  const LegendaKategorii({super.key});

  @override
  Widget build(BuildContext context) {
    final barva = Theme.of(context).colorScheme.onSurfaceVariant;
    final styl = Theme.of(context).textTheme.bodySmall?.copyWith(color: barva);
    Widget polozka(KategorieLovu k) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(k.ikona, size: 16, color: barva),
        const SizedBox(width: 4),
        Text(k.nazev, style: styl),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final k in [KategorieLovu.samec, KategorieLovu.samice, KategorieLovu.mlade]) polozka(k),
      ],
    );
  }
}
