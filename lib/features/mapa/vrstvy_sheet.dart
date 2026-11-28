import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'mapa_stav.dart';

Future<void> ukazVrstvy(BuildContext context) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const _VrstvySheet());

class _VrstvySheet extends ConsumerWidget {
  const _VrstvySheet();

  static const _ikony = {
    Podklad.turisticka: Icons.terrain_outlined,
    Podklad.zakladni: Icons.map_outlined,
    Podklad.ortofoto: Icons.satellite_alt_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nastaveniMapyProvider);
    final ovladac = ref.read(nastaveniMapyProvider.notifier);
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vrstvy mapy', style: text.titleLarge),
            const SizedBox(height: 12),
            Text('Podklad', style: text.labelLarge),
            RadioGroup<Podklad>(
              groupValue: n.podklad,
              onChanged: (v) => ovladac.nastav(n.copyWith(podklad: v)),
              child: Column(
                children: [
                  for (final p in Podklad.values)
                    RadioListTile<Podklad>(
                      contentPadding: EdgeInsets.zero,
                      value: p,
                      secondary: Icon(_ikony[p]),
                      title: Text(p.nazev),
                      subtitle: Text(p.popis),
                    ),
                ],
              ),
            ),
            const Divider(height: 24),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hranice honiteb'),
              subtitle: const Text(
                'Podle NLI, při větším přiblížení. Jen s internetem, uložené honitby jsou vidět i offline.',
              ),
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
            const SizedBox(height: 4),
            Text(
              'Každý podklad jde stáhnout pro použití bez signálu v části Více › Offline mapy.',
              style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
