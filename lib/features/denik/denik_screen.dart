import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/zverina.dart';
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';
import '../zarizeni/doplneni.dart';
import '../plan_lovu/plan_lovu_karta.dart';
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

    final doplneni = ref.watch(doplneniProvider).value ?? const <Doplneni>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Deník'),
        actions: [
          IconButton(
            tooltip: 'Objednávka vyšetření pro SVÚ',
            icon: const Icon(Icons.science_outlined),
            onPressed: () => context.push('/denik/svu'),
          ),
        ],
      ),
      body: zarizeni.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Deník se nepodařilo načíst: $e')),
        data: (seznam) => ListView(
          padding: Mezery.obrazovka,
          children: [
            const PlanLovuKarta(),
            NadpisSekce(
              'Úlovky · ${ulovky.length}',
              akce: TextButton.icon(
                onPressed: () => context.push('/denik/ulovek/novy'),
                icon: const Icon(Icons.add),
                label: const Text('Přidat'),
              ),
            ),
            if (ulovky.isEmpty)
              const PrazdnyStav(ikona: Icons.emoji_nature_outlined, text: 'Zatím žádný úlovek')
            else
              SkupinaKarta(
                children: [
                  for (final u in ulovky)
                    Builder(
                      builder: (context) {
                        final upozorneni = upozorneniUlovku(u, vysetreni: vysetreni);
                        final chyba = upozorneni.any((x) => x.zavaznost == Zavaznost.chyba);
                        return ListTile(
                          leading: IkonaDruhu(u.druh),
                          title: Text(nazevUlovku(u)),
                          subtitle: Text(datum.format(u.datum)),
                          trailing: chyba
                              ? Icon(Icons.error_outline, color: barvy.error, semanticLabel: 'Něco chybí')
                              : const Icon(Icons.chevron_right),
                          onTap: () => context.push('/denik/ulovek/${u.id}'),
                        );
                      },
                    ),
                ],
              ),
            NadpisSekce('Zařízení a místa · ${seznam.length}'),
            if (seznam.isEmpty)
              const PrazdnyStav(
                ikona: Icons.add_location_alt_outlined,
                text: 'Zatím žádné. Přidáte je dlouhým stiskem na mapě.',
              )
            else
              SkupinaKarta(
                children: [
                  for (final z in seznam)
                    ListTile(
                      leading: Icon(z.typ.ikona),
                      title: Text(z.nazev),
                      subtitle: Text(z.typ.nazev),
                      trailing: z.typ.doplnujeSe ? stitekDoplneni(context, odhadDoplneni(z, doplneni)) : null,
                      onTap: () => ukazDetailZarizeni(context, z),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
