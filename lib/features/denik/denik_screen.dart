import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../data/providers.dart';
import '../../data/zverina.dart';
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';
import '../zarizeni/doplneni.dart';
import '../plan_lovu/plan_lovu_karta.dart';
import '../mapa/detail_zarizeni_sheet.dart';
import '../ulovky/ulovek_detail.dart' show nazevUlovku;

/// Deník: plán lovu, úlovky a uložená zařízení. Vycházky a pozorování přibudou.
///
/// Každá část je samostatný widget s vlastními daty. Ukáže se, jakmile má svá
/// data, a při změně se překreslí jen ona.
class DenikScreen extends StatelessWidget {
  const DenikScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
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
    body: ListView(padding: Mezery.obrazovka, children: const [PlanLovuKarta(), _Ulovky(), _ZarizeniAMista()]),
  );
}

class _Ulovky extends ConsumerWidget {
  const _Ulovky();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stav = ref.watch(ulovkyProvider);
    final vysetreni = ref.watch(vysetreniPodleUlovkuProvider);
    final barvy = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NadpisSekce(
          stav.hasValue ? 'Úlovky · ${stav.value!.length}' : 'Úlovky',
          akce: TextButton.icon(
            onPressed: () => context.push('/denik/ulovek/novy'),
            icon: const Icon(Icons.add),
            label: const Text('Přidat'),
          ),
        ),
        CastObrazovky(
          stav,
          obsah: (ulovky) => ulovky.isEmpty
              ? const PrazdnyStav(ikona: Icons.emoji_nature_outlined, text: 'Zatím žádný úlovek')
              : SeznamPoCastech(
                  pocet: ulovky.length,
                  radek: (context, i) {
                    final u = ulovky[i];
                    // Dokud nejsou načtená vyšetření, nehlásíme, že chybí.
                    final chyba =
                        vysetreni != null &&
                        upozorneniUlovku(
                          u,
                          vysetreni: vysetreni[u.id] ?? const [],
                        ).any((x) => x.zavaznost == Zavaznost.chyba);
                    return ListTile(
                      leading: IkonaDruhu(u.druh),
                      title: Text(nazevUlovku(u)),
                      subtitle: Text(formatDatum(u.datum)),
                      trailing: chyba
                          ? Icon(Icons.error_outline, color: barvy.error, semanticLabel: 'Něco chybí')
                          : const Icon(Icons.chevron_right),
                      onTap: () => context.push('/denik/ulovek/${u.id}'),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ZarizeniAMista extends ConsumerWidget {
  const _ZarizeniAMista();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stav = ref.watch(zarizeniProvider);
    final doplneni = ref.watch(doplneniPodleZarizeniProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NadpisSekce(stav.hasValue ? 'Zařízení a místa · ${stav.value!.length}' : 'Zařízení a místa'),
        CastObrazovky(
          stav,
          obsah: (seznam) => seznam.isEmpty
              ? const PrazdnyStav(
                  ikona: Icons.add_location_alt_outlined,
                  text: 'Zatím žádné. Přidáte je dlouhým stiskem na mapě.',
                )
              : SeznamPoCastech(
                  pocet: seznam.length,
                  radek: (context, i) {
                    final z = seznam[i];
                    return ListTile(
                      leading: Icon(z.typ.ikona),
                      title: Text(z.nazev),
                      subtitle: Text(z.typ.nazev),
                      trailing: z.typ.doplnujeSe && doplneni != null
                          ? stitekDoplneni(context, odhadDoplneni(z, doplneni[z.id] ?? const []))
                          : null,
                      onTap: () => ukazDetailZarizeni(context, z),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
