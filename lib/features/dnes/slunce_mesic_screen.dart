import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/astro/mesic.dart';
import '../../core/cas.dart';
import '../../core/svetlo.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'astro_grafy.dart';
import 'datum_v_zahlavi.dart';
import 'dnes_screen.dart';
import 'meteo_prvky.dart';
import 'slunecni_casy.dart';

/// Průběh dne, sluneční časy a Měsíc. Počítá se v telefonu, takže funguje
/// i bez signálu.
class SlunceMesicScreen extends ConsumerStatefulWidget {
  const SlunceMesicScreen({super.key});

  @override
  ConsumerState<SlunceMesicScreen> createState() => _SlunceMesicScreenState();
}

class _SlunceMesicScreenState extends ConsumerState<SlunceMesicScreen> with TikaPoMinutach {
  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final misto = sledujMisto(ref);
    final svetlo = svetloK(ted, misto.lat, misto.lon);
    final mesic = osvetleniMesice(ted);
    final casy = casyMesice(ceskyDen(ted), misto.lat, misto.lon);
    final tlumeny = Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant);

    Widget cas(DateTime? kdy, String popis, String chybi) => Expanded(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hodina(kdy), style: Rozmery.text.copyWith(fontSize: 21, height: 1.35, fontWeight: FontWeight.w700)),
            Text(kdy == null ? chybi : popis, style: tlumeny),
          ],
        ),
      ),
    );

    return Obrazovka(
      nadpis: 'Slunce a Měsíc',
      vlevo: const Zpet('Dnes', adresa: '/dnes'),
      uprostred: const DatumVZahlavi(),
      onInfo: () => ukazVysvetlivky(context),
      children: [
        const SizedBox(height: 10),
        Panel(
          child: Column(
            children: [
              NadpisSvetla(svetlo),
              const SizedBox(height: 16),
              SlunecniKrivka(ted: ted, lat: misto.lat, lon: misto.lon),
              const SizedBox(height: 12),
              SlunecniCasyRadek(svetlo: svetlo),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 28, 0, 22),
          child: Row(
            children: [
              MesicniKotouc(osvetleni: mesic, velikost: 62),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mesic.nazevFaze.nazev, style: Rozmery.polozka.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text('Osvětleno ${(mesic.osvetleno * 100).round()} %', style: tlumeny.copyWith(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: barvy.outlineVariant)),
          ),
          child: casy.staleNad || casy.stalePod
              ? Text('Měsíc je dnes celý den ${casy.staleNad ? 'nad obzorem' : 'pod obzorem'}', style: Rozmery.text)
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Měsíc vychází každý den asi o 50 minut později, jednou za
                      // měsíc proto východ nebo západ na daný den nepřipadne.
                      cas(casy.vychod, 'Východ měsíce', 'Měsíc vyjde až po půlnoci'),
                      VerticalDivider(width: 33, color: barvy.outlineVariant),
                      cas(casy.zapad, 'Západ měsíce', 'Měsíc zapadne až po půlnoci'),
                    ],
                  ),
                ),
        ),
        RadekOdkazu(ikona: Lucide.cloud, text: 'Počasí', onTap: () => context.go('/dnes/pocasi')),
        RadekOdkazu(ikona: Lucide.calendarDays, text: 'Doby lovu', onTap: () => context.go('/dnes/doby-lovu')),
        const SizedBox(height: 8),
        Text(sledujNazevMista(ref), textAlign: TextAlign.center, style: tlumeny),
      ],
    );
  }
}
