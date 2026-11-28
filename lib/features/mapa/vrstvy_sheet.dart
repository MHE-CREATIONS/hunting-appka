import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'mapa_stav.dart';

Future<void> ukazVrstvy(BuildContext context) =>
    showModalBottomSheet<void>(context: context, builder: (_) => const _VrstvySheet());

class _VrstvySheet extends ConsumerWidget {
  const _VrstvySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nastaveniMapyProvider);
    final ovladac = ref.read(nastaveniMapyProvider.notifier);
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vrstvy mapy', style: text.titleLarge),
            const SizedBox(height: 16),
            Text('Podklad', style: text.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<Podklad>(
              segments: const [
                ButtonSegment(value: Podklad.mapa, label: Text('Mapa'), icon: Icon(Icons.map_outlined)),
                ButtonSegment(
                  value: Podklad.ortofoto,
                  label: Text('Ortofoto'),
                  icon: Icon(Icons.satellite_alt_outlined),
                ),
              ],
              selected: {n.podklad},
              onSelectionChanged: (v) => ovladac.nastav(n.copyWith(podklad: v.first)),
              style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 56))),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hranice honiteb'),
              subtitle: const Text('Podle NLI, viditelné od přiblížení na okres. Jen online.'),
              value: n.hraniceHoniteb,
              onChanged: (v) => ovladac.nastav(n.copyWith(hraniceHoniteb: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Zařízení a místa'),
              subtitle: const Text('Posedy, vnadiště, krmelce a další body'),
              value: n.zarizeni,
              onChanged: (v) => ovladac.nastav(n.copyWith(zarizeni: v)),
            ),
            if (n.podklad == Podklad.ortofoto)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Ortofoto se zatím načítá jen s internetem. Offline je dostupná základní mapa.',
                  style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
