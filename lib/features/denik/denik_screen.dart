import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../widgets/spolecne.dart';
import '../mapa/detail_zarizeni_sheet.dart';

/// Deník. Zatím ukazuje uložená zařízení a místa, vycházky, úlovky
/// a pozorování přibudou s dalšími moduly.
class DenikScreen extends ConsumerWidget {
  const DenikScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zarizeni = ref.watch(zarizeniProvider);
    final barvy = Theme.of(context).colorScheme;
    final datum = DateFormat('d. M. yyyy', 'cs');

    return Scaffold(
      appBar: AppBar(title: const Text('Deník')),
      body: zarizeni.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Deník se nepodařilo načíst: $e')),
        data: (seznam) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Karta(
              nadpis: 'Vycházky, úlovky a pozorování',
              ikona: Icons.menu_book_outlined,
              child: Pripravujeme(
                'Časová osa, filtry a statistiky za sezónu přibudou s moduly Úlovky a Deník vycházek.',
              ),
            ),
            const SizedBox(height: 20),
            Text('Zařízení a místa (${seznam.length})', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (seznam.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Zatím žádné. Na mapě dlouze podržte prst v místě posedu, vnadiště nebo krmelce.',
                  style: TextStyle(color: barvy.onSurfaceVariant, fontSize: 16),
                ),
              ),
            for (final z in seznam)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Icon(z.typ.ikona),
                title: Text(z.nazev),
                subtitle: Text('${z.typ.nazev} · ${datum.format(z.vytvoreno)}'),
                onTap: () => ukazDetailZarizeni(context, z),
              ),
          ],
        ),
      ),
    );
  }
}
