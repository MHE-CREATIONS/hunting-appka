import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../widgets/spolecne.dart';
import '../zarizeni/doplneni.dart';

final _datum = DateFormat('d. M. y', 'cs');
final _cislo = NumberFormat('0.##', 'cs');

Future<void> ukazDetailZarizeni(BuildContext context, Zarizeni z) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => _DetailZarizeni(z.id));

class _DetailZarizeni extends ConsumerWidget {
  const _DetailZarizeni(this.id);

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final z = ref.watch(zarizeniProvider).value?.where((z) => z.id == id).firstOrNull;
    if (z == null) return const SizedBox(height: 120);
    final vse = ref.watch(doplneniProvider).value ?? const <Doplneni>[];
    final historie = vse.where((d) => d.zarizeniId == z.id).toList();
    final odhad = odhadDoplneni(z, vse);
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(z.typ.ikona, color: barvy.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(z.nazev, style: text.titleLarge),
                        Text(z.typ.nazev, style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Smazat místo',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _smaz(context, ref, z),
                  ),
                ],
              ),
              if (z.poznamka != null) ...[const SizedBox(height: 12), Text(z.poznamka!, style: text.bodyMedium)],
              if (z.typ.doplnujeSe) ...[
                const NadpisSekce('Doplňování'),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Udaj(
                          popis: 'Naposledy',
                          hodnota: odhad.posledni == null ? '–' : _datum.format(odhad.posledni!.datum),
                        ),
                      ),
                      Expanded(
                        child: _Udaj(
                          popis: odhad.zOdhadu ? 'Spotřeba (odhad)' : 'Spotřeba',
                          hodnota: odhad.spotrebaZaDen == null
                              ? 'nastavit'
                              : '${_cislo.format(odhad.spotrebaZaDen)} ${odhad.posledni?.jednotka ?? z.jednotka ?? 'kg'}/den',
                          onTap: () => _nastavSpotrebu(context, ref, z),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                stitekDoplneni(context, odhad),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => zapisDoplneni(context, z),
                      icon: const Icon(Icons.add),
                      label: const Text('Zapsat doplnění'),
                    ),
                  ),
                ),
                if (historie.isNotEmpty) ...[
                  const NadpisSekce('Historie'),
                  for (final d in historie.take(10))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('${d.material} · ${formatMnozstvi(d.mnozstvi, d.jednotka)}'),
                      subtitle: d.zbytek == null ? null : Text('zbývalo ${formatMnozstvi(d.zbytek!, d.jednotka)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_datum.format(d.datum)),
                          IconButton(
                            tooltip: 'Smazat záznam',
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => ref.read(databazeProvider).smazDoplneni(d.id),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
              const NadpisSekce('Poloha'),
              Text(
                '${z.lat.toStringAsFixed(5)} N, ${z.lon.toStringAsFixed(5)} E · přidáno ${_datum.format(z.vytvoreno)}',
                style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _nastavSpotrebu(BuildContext context, WidgetRef ref, Zarizeni z) async {
    final ovladac = TextEditingController(text: z.denniSpotreba == null ? '' : _cislo.format(z.denniSpotreba));
    final vysledek = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Spotřeba za den'),
        content: TextField(
          controller: ovladac,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            suffixText: '${z.jednotka ?? 'kg'}/den',
            helperText: 'Použije se, dokud nebude dost záznamů pro odhad.',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Zrušit')),
          TextButton(onPressed: () => Navigator.pop(c, ovladac.text), child: const Text('Uložit')),
        ],
      ),
    );
    ovladac.dispose();
    if (vysledek == null) return;
    final v = double.tryParse(vysledek.replaceAll(',', '.').trim());
    await ref.read(databazeProvider).upravZarizeni(z.id, ZarizeniTabulkaCompanion(denniSpotreba: Value(v)));
  }

  Future<void> _smaz(BuildContext context, WidgetRef ref, Zarizeni z) async {
    final potvrzeno = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Smazat „${z.nazev}“?'),
        content: const Text('Místo zmizí z mapy i z deníku včetně historie doplnění.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Ponechat')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Smazat')),
        ],
      ),
    );
    if (potvrzeno != true) return;
    await ref.read(databazeProvider).smazZarizeni(z.id);
    if (context.mounted) Navigator.of(context).pop();
  }
}

class _Udaj extends StatelessWidget {
  const _Udaj({required this.popis, required this.hodnota, this.onTap});

  final String popis;
  final String hodnota;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(popis, style: text.bodySmall?.copyWith(color: barvy.onSurfaceVariant)),
            Row(
              children: [
                Flexible(child: Text(hodnota, style: text.titleMedium)),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.edit_outlined, size: 16, color: barvy.onSurfaceVariant),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
