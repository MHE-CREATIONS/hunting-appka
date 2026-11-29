import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Rychlá volba záznamu z prostředního tlačítka (+).
Future<void> ukazZaznam(BuildContext context) =>
    showModalBottomSheet<void>(context: context, builder: (_) => const _ZaznamSheet());

class _ZaznamSheet extends StatelessWidget {
  const _ZaznamSheet();

  @override
  Widget build(BuildContext context) {
    void pripravujeme(String co) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$co přibude v dalším kroku vývoje.')));
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text('Nový záznam', style: Theme.of(context).textTheme.titleLarge),
            ),
            ListTile(
              leading: const Icon(Icons.add_location_alt_outlined),
              title: const Text('Nové zařízení nebo místo'),
              subtitle: const Text('Dlouze podržte prst na mapě v místě zařízení'),
              onTap: () {
                Navigator.of(context).pop();
                context.go('/mapa');
              },
            ),
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('Pozorování'),
              onTap: () => pripravujeme('Pozorování'),
            ),
            ListTile(
              leading: const Icon(Icons.gps_fixed),
              title: const Text('Výstřel a nástřel'),
              onTap: () => pripravujeme('Záznam nástřelu'),
            ),
            ListTile(
              leading: const Icon(Icons.emoji_nature_outlined),
              title: const Text('Úlovek'),
              subtitle: const Text('Plomba, prohlídka, vyšetření a naložení'),
              onTap: () {
                Navigator.of(context).pop();
                context.push('/denik/ulovek/novy');
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Doplnění zařízení'),
              onTap: () => pripravujeme('Záznam doplnění'),
            ),
          ],
        ),
      ),
    );
  }
}
