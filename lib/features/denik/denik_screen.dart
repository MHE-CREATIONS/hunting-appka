import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/zverina.dart';
import '../../widgets/spolecne.dart';
import '../mapa/detail_zarizeni_sheet.dart';
import '../ulovky/ulovek_detail.dart' show nazevUlovku;

/// Deník: úlovky a uložená zařízení. Vycházky a pozorování přibudou.
class DenikScreen extends ConsumerWidget {
  const DenikScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zarizeni = ref.watch(zarizeniProvider);
    final ulovky = ref.watch(ulovkyProvider).value ?? const <Ulovek>[];
    final vysetreni = ref.watch(vysetreniProvider).value ?? const <Vysetreni>[];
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
            Row(
              children: [
                Expanded(child: Text('Úlovky (${ulovky.length})', style: Theme.of(context).textTheme.titleMedium)),
                TextButton.icon(
                  onPressed: () => context.push('/denik/svu'),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Objednávka SVÚ'),
                ),
              ],
            ),
            if (ulovky.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Zatím žádné. Úlovek přidáte tlačítkem + dole.',
                  style: TextStyle(color: barvy.onSurfaceVariant, fontSize: 16),
                ),
              ),
            for (final u in ulovky)
              Builder(
                builder: (context) {
                  final upozorneni = upozorneniUlovku(u, vysetreni: vysetreni);
                  final chyba = upozorneni.any((x) => x.zavaznost == Zavaznost.chyba);
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: const Icon(Icons.emoji_nature_outlined),
                    title: Text(nazevUlovku(u)),
                    subtitle: Text('${datum.format(u.datum)} · ${u.zpusob.nazev}'),
                    trailing: chyba ? Icon(Icons.error_outline, color: barvy.error, semanticLabel: 'Něco chybí') : null,
                    onTap: () => context.push('/denik/ulovek/${u.id}'),
                  );
                },
              ),
            const SizedBox(height: 12),
            const Karta(
              nadpis: 'Vycházky a pozorování',
              ikona: Icons.menu_book_outlined,
              child: Pripravujeme('Časová osa, filtry a statistiky za sezónu přibudou s Deníkem vycházek.'),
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
