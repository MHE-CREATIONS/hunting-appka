import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/motivy.dart';
import '../../widgets/spolecne.dart';
import 'mapa_stav.dart';

/// Autoři právě zobrazené mapy v levém dolním rohu. Nahrazuje modré „i“
/// knihovny MapLibre, které vypadalo jako chyba mapy. Licence dat
/// (OpenStreetMap, OpenMapTiles, ČÚZK) uvedení na mapě vyžadují, proto popisek
/// neodstraňovat ani nezakrývat.
class ZdrojeMapy extends ConsumerWidget {
  const ZdrojeMapy({super.key});

  /// Výška plochy pro klepnutí. Samotný popisek je nízký a leží u spodního okraje.
  static const vyska = 40.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nastaveniMapyProvider);
    final barvy = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Zdroje mapy',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ukazInfo(context, 'Zdroje mapy', [
          n.podklad.zdroj,
          if (n.katastr) 'Katastrální mapa © ČÚZK (CC BY 4.0).',
          if (n.hraniceHoniteb) 'Hranice honiteb © Národní lesnický institut, zobrazení není právně závazné.',
          'Všechny zdroje dat jsou ve Více, O aplikaci.',
        ]),
        child: Container(
          constraints: const BoxConstraints(minHeight: vyska),
          padding: const EdgeInsets.only(left: 6, bottom: 6, right: 12),
          // Jen tak široké jako popisek, ať vedle něj jde klepat do mapy.
          child: Align(
            alignment: Alignment.bottomLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: DecoratedBox(
              // Poloprůhledný podklad, ať je text čitelný i na ortofotu.
              decoration: BoxDecoration(color: barvy.surface.withValues(alpha: 0.7), borderRadius: Zaobleni.drobny),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  n.podklad.autori,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: Pisma.rozhrani, fontSize: 11, color: barvy.onSurfaceVariant),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
