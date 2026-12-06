import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';

Future<void> ukazDetailZarizeni(BuildContext context, Zarizeni z) =>
    showModalBottomSheet<void>(context: context, builder: (_) => _DetailZarizeni(z));

class _DetailZarizeni extends ConsumerWidget {
  const _DetailZarizeni(this.z);

  final Zarizeni z;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(z.typ.ikona, color: barvy.primary, size: 32),
                const SizedBox(width: 12),
                Expanded(child: Text(z.nazev, style: text.titleLarge)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${z.typ.nazev} · přidáno ${DateFormat('d. M. yyyy', 'cs').format(z.vytvoreno)}',
              style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
            ),
            Text(
              '${z.lat.toStringAsFixed(5)} N, ${z.lon.toStringAsFixed(5)} E',
              style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
            ),
            if (z.poznamka != null) ...[const SizedBox(height: 12), Text(z.poznamka!, style: text.bodyLarge)],
            const SizedBox(height: 12),
            Text(
              z.typ.doplnujeSe
                  ? 'Záznam doplnění a odhad dalšího termínu přibude v modulu Zařízení.'
                  : 'Fotky, stav a historie přibudou v modulu Zařízení.',
              style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text('Smazat místo'),
                onPressed: () async {
                  final potvrzeno = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: Text('Smazat „${z.nazev}“?'),
                      content: const Text('Místo zmizí z mapy i z deníku. Tento krok nejde vrátit.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Ponechat')),
                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Smazat')),
                      ],
                    ),
                  );
                  if (potvrzeno != true) return;
                  await ref.read(databazeProvider).smazZarizeni(z.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
