import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/doby_lovu.dart';
import '../../widgets/spolecne.dart';

final _datum = DateFormat('d. M.', 'cs');

String formatDatum(DateTime d) => _datum.format(d);

/// Doby lovu: výchozí pohled „co lze lovit dnes“, přepnutí na celý přehled.
class DobyLovuScreen extends StatefulWidget {
  const DobyLovuScreen({super.key, this.den});

  /// Pro testy, jinak dnešek.
  final DateTime? den;

  @override
  State<DobyLovuScreen> createState() => _DobyLovuScreenState();
}

class _DobyLovuScreenState extends State<DobyLovuScreen> {
  bool _prehled = false;

  @override
  Widget build(BuildContext context) {
    final den = widget.den ?? DateTime.now();
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Doby lovu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Dnes lze lovit'), icon: Icon(Icons.today_outlined)),
              ButtonSegment(value: true, label: Text('Celý přehled'), icon: Icon(Icons.list_alt)),
            ],
            selected: {_prehled},
            onSelectionChanged: (v) => setState(() => _prehled = v.first),
            style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 52))),
          ),
          const SizedBox(height: 16),
          if (_prehled) ..._celyPrehled(den, text, barvy) else ..._dnes(den, text, barvy),
          const SizedBox(height: 20),
          Karta(
            nadpis: 'Výjimky',
            ikona: Icons.info_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final v in vyjimkyDobLovu)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('• $v', style: text.bodyMedium),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$zdrojDobLovu Přehled slouží pro orientaci. Rozhoduje znění předpisů a pokyny uživatele honitby.',
            style: text.bodySmall?.copyWith(color: barvy.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  List<Widget> _dnes(DateTime den, TextTheme text, ColorScheme barvy) {
    final dnes = lzeLovitDnes(den);
    final brzy = brzyZacina(den);
    return [
      Text(
        'Dnes ${DateFormat('EEEE d. M. y', 'cs').format(den)} v běžné honitbě',
        style: text.bodyLarge?.copyWith(color: barvy.onSurfaceVariant),
      ),
      const SizedBox(height: 8),
      for (final s in SkupinaZvere.values)
        if (dnes.where((p) => p.skupina == s).toList() case final seznam when seznam.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(s.nazev, style: text.titleMedium?.copyWith(color: barvy.primary)),
          ),
          for (final p in seznam) _Radek(p, den: den),
        ],
      if (brzy.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          child: Text('Brzy začíná', style: text.titleMedium?.copyWith(color: barvy.primary)),
        ),
        for (final (p, od) in brzy)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(p.nazev),
            subtitle: Text(p.textObdobi),
            trailing: Text('od ${formatDatum(od)}', style: text.bodyLarge),
          ),
      ],
    ];
  }

  List<Widget> _celyPrehled(DateTime den, TextTheme text, ColorScheme barvy) {
    final pravidla = pravidlaK(den);
    return [
      for (final s in SkupinaZvere.values) ...[
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(s.nazev, style: text.titleMedium?.copyWith(color: barvy.primary)),
        ),
        for (final p in pravidla.where((p) => p.skupina == s)) _Radek(p, den: den, prehled: true),
      ],
    ];
  }
}

class _Radek extends StatelessWidget {
  const _Radek(this.p, {required this.den, this.prehled = false});

  final DobaLovu p;
  final DateTime den;
  final bool prehled;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final obdobi = p.obdobiK(den);
    final lze = obdobi != null;
    final konec = obdobi == null || obdobi.celorocne ? null : obdobi.konecPro(den);
    final detail = [
      if (prehled || konec == null) p.textObdobi,
      if (!prehled && konec != null) 'do ${formatDatum(konec)}',
      if (p.platiDo != null) 'platí do ${DateFormat('d. M. y', 'cs').format(p.platiDo!)}',
      if (p.poznamka != null) p.poznamka!,
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        lze ? Icons.check_circle : Icons.block,
        color: lze ? barvy.primary : barvy.onSurfaceVariant,
        semanticLabel: lze ? 'Lze lovit' : 'Nelze lovit',
      ),
      title: Text(p.nazev, style: text.bodyLarge),
      subtitle: Text(detail),
      trailing: p.ustanoveni == null ? null : Text(p.ustanoveni!, style: text.bodySmall),
    );
  }
}
