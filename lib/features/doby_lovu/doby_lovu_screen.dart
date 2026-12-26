import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/doby_lovu.dart';
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';
import 'druh_radek.dart';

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
    final platna = poDruzich(pravidlaK(den).where(odpovida));
    // V pohledu „Dnes“ druhy, u kterých lze lovit aspoň něco. Zavřené kategorie
    // zůstanou vidět tlumeně, ať je jasné, co se lovit nesmí.
    final druhy = {
      for (final MapEntry(key: druh, value: seznam) in platna.entries)
        if (prehled || seznam.any((p) => p.lzeLovit(den))) druh: seznam,
    };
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
          const SizedBox(height: 12),
          const LegendaKategorii(),
          for (final s in SkupinaZvere.values)
            if (druhy.entries.where((e) => e.value.first.skupina == s).toList() case final radky
                when radky.isNotEmpty) ...[
              NadpisSekce(s.nazev),
              SkupinaKarta(
                children: [
                  if (prehled) OsaMesicu(den: den),
                  for (final MapEntry(key: druh, value: seznam) in radky)
                    prehled
                        ? DruhRok(druh: druh, pravidla: seznam, den: den)
                        : DruhDnes(druh: druh, pravidla: seznam, den: den),
                ],
              ),
            ],
          if (druhy.isEmpty) const PrazdnyStav(ikona: Icons.search_off, text: 'Nic neodpovídá hledání.'),
          if (brzy.isNotEmpty) ...[
            const NadpisSekce('Brzy začíná'),
            SkupinaKarta(
              children: [
                for (final (p, od) in brzy)
                  ListTile(
                    leading: IkonaDruhu(p.druh),
                    title: Text(p.druh),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final k in p.ikonyKategorii)
                          Icon(k.ikona, size: 18, color: barvy.primary, semanticLabel: k.nazev),
                        const SizedBox(width: 6),
                        Text(
                          'od ${formatDatum(od)}',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: barvy.primary),
                        ),
                      ],
                    ),
                    onTap: () => ukazDetailDruhu(context, p.druh, platna[p.druh] ?? [p]),
                  ),
              ],
            ),
          ],
        ],
      ),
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
        Flexible(child: Text(k.nazev, style: styl)),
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
