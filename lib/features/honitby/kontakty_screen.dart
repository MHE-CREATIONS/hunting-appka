import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../widgets/spolecne.dart';
import 'kontakty.dart';

/// Všechny uložené kontakty podle honiteb. Funguje bez dat, takže jde zavolat
/// i ve chvíli, kdy mapa nebo NLI neodpovídá.
class KontaktyScreen extends ConsumerWidget {
  const KontaktyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Kontakty na honitby'), actions: const [infoKontakty]),
    body: CastObrazovky(
      ref.watch(kontaktyProvider),
      obsah: (kontakty) {
        if (kontakty.isEmpty) {
          return const PrazdnyStav(
            ikona: Icons.contact_phone_outlined,
            text: 'Zatím žádný kontakt.\nKlepněte na mapě na honitbu a uložte ho.',
          );
        }
        // Stejný název má v Česku i víc honiteb, proto se skupiny dělají podle kódu.
        final podleHonitby = <String, List<KontaktHonitby>>{};
        for (final k in kontakty) {
          (podleHonitby[k.honitbaKod] ??= []).add(k);
        }
        return ListView(
          padding: Mezery.obrazovka,
          children: [
            for (final (i, skupina) in podleHonitby.values.indexed) ...[
              NadpisSekce(skupina.first.honitbaNazev, prvni: i == 0),
              SkupinaKarta(
                children: [
                  for (final k in skupina) RadekKontaktu.ulozeny(k, onTap: () => upravKontakt(context, kontakt: k)),
                ],
              ),
            ],
          ],
        );
      },
    ),
  );
}
