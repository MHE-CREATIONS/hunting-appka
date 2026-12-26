import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../widgets/spolecne.dart';
import '../doklady/doklady_screen.dart';

/// Rozcestník Více. Číslo u dokladů = kolik jich končí nebo už neplatí.
class ViceScreen extends ConsumerWidget {
  const ViceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barvy = Theme.of(context).colorScheme;
    final ted = DateTime.now();
    final doklady = ref.watch(dokladyProvider).value ?? const [];
    final pozornost = doklady
        .where((d) => {StavDokladu.neplatny, StavDokladu.brzyKonci}.contains(stavDokladu(d, ted)))
        .length;

    Widget polozka(IconData ikona, String nazev, String cesta, {Widget? stitek}) => ListTile(
      leading: Icon(ikona),
      title: Text(nazev),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [?stitek, const SizedBox(width: 4), const Icon(Icons.chevron_right)],
      ),
      onTap: () => context.go(cesta),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Více')),
      body: ListView(
        padding: Mezery.obrazovka,
        children: [
          const NadpisSekce('Honitba a mapa', prvni: true),
          SkupinaKarta(
            children: [
              polozka(Icons.forest_outlined, 'Honitby', '/vice/honitby'),
              polozka(Icons.contact_phone_outlined, 'Kontakty na honitby', '/vice/kontakty'),
              polozka(Icons.fact_check_outlined, 'Plán lovu', '/vice/plan'),
              polozka(Icons.download_for_offline_outlined, 'Offline mapy', '/vice/offline'),
              polozka(Icons.event_note_outlined, 'Doby lovu', '/vice/doby-lovu'),
            ],
          ),
          const NadpisSekce('Evidence'),
          SkupinaKarta(
            children: [
              polozka(
                Icons.badge_outlined,
                'Doklady a termíny',
                '/vice/doklady',
                stitek: pozornost == 0 ? null : Stitek('$pozornost', barva: barvy.primary, ikona: Icons.schedule),
              ),
              polozka(Icons.label_outline, 'Plomby', '/vice/plomby'),
            ],
          ),
          const NadpisSekce('Aplikace'),
          SkupinaKarta(
            children: [
              polozka(Icons.palette_outlined, 'Vzhled', '/vice/vzhled'),
              polozka(Icons.info_outline, 'O aplikaci', '/vice/o-aplikaci'),
            ],
          ),
        ],
      ),
    );
  }
}
