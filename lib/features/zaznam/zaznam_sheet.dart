import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/spolecne.dart';
import '../zarizeni/doplneni.dart';

/// Rychlá volba záznamu z prostředního tlačítka (+).
Future<void> ukazZaznam(BuildContext context) =>
    showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => const _ZaznamSheet());

class _ZaznamSheet extends StatelessWidget {
  const _ZaznamSheet();

  @override
  Widget build(BuildContext context) {
    // Kontext pod sheetem (sheet se po volbě zavře).
    final rodic = Navigator.of(context, rootNavigator: true).context;

    Widget volba(IconData ikona, String nazev, VoidCallback? akce) => ListTile(
      leading: Icon(ikona),
      title: Text(nazev),
      enabled: akce != null,
      trailing: akce == null ? const Stitek('Brzy') : null,
      onTap: akce == null
          ? null
          : () {
              Navigator.of(context).pop();
              akce();
            },
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Nový záznam', style: Theme.of(context).textTheme.titleLarge),
            ),
            volba(Icons.emoji_nature_outlined, 'Úlovek', () => rodic.push('/denik/ulovek/novy')),
            volba(Icons.inventory_2_outlined, 'Doplnění zařízení', () => vyberZarizeniKDoplneni(rodic)),
            volba(Icons.add_location_alt_outlined, 'Zařízení nebo místo', () {
              rodic.go('/mapa');
              ScaffoldMessenger.of(rodic)
                  .showSnackBar(const SnackBar(content: Text('Dlouze podržte prst na mapě v místě zařízení.')));
            }),
            volba(Icons.badge_outlined, 'Doklad nebo termín', () => rodic.go('/vice/doklady')),
            volba(Icons.visibility_outlined, 'Pozorování', null),
            volba(Icons.gps_fixed, 'Výstřel a nástřel', null),
          ],
        ),
      ),
    );
  }
}
