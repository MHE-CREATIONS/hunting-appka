import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cas.dart';
import '../../data/meteo/meteo.dart';
import '../../data/meteo/meteo_popisy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'datum_v_zahlavi.dart';
import 'meteo_prvky.dart';
import 'slunecni_casy.dart';
import 'vitr.dart';

/// Podrobnosti aktuálního počasí.
class PocasiScreen extends ConsumerWidget {
  const PocasiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barvy = Theme.of(context).colorScheme;
    final p = predpovedKZobrazeni(ref.watch(meteoProvider));
    final tlumeny = Rozmery.poznamka.copyWith(fontSize: 14, color: barvy.onSurfaceVariant);
    final ted = ref.watch(hodinyProvider)();
    return Obrazovka(
      nadpis: 'Počasí',
      vlevo: const Zpet('Dnes', adresa: '/dnes'),
      uprostred: const DatumVZahlavi(),
      onInfo: () => ukazVysvetlivky(context),
      onObnovit: () => obnovMeteo(ref),
      children: [
        if (p != null) _Teplota(p),
        const StavMeteo(),
        if (p != null) ...[
          _Vitr(p.aktualni),
          const SizedBox(height: 14),
          ..._hodnoty(p),
          const SizedBox(height: 14),
          Text(
            '${sledujNazevMista(ref)} · Aktualizováno ${kdyStazeno(p.stazeno, ted)}'
            '${p.stav == StavPredpovedi.obnovujeSe ? ' · načítám novou předpověď' : ''}',
            style: tlumeny.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 14),
        ],
        RadekOdkazu(
          ikona: Lucide.clock,
          text: 'Předpověď',
          udaj: '48 hodin',
          onTap: () => context.go('/dnes/predpoved'),
        ),
        RadekOdkazu(ikona: Lucide.sunrise, text: 'Slunce a Měsíc', onTap: () => context.go('/dnes/slunce-mesic')),
      ],
    );
  }

  List<Widget> _hodnoty(MeteoPredpoved p) {
    final a = p.aktualni;
    final dvanact = p.hodiny.take(12);
    final prvni = dvanact.where((h) => h.srazky >= 0.1).firstOrNull;
    return [
      _Hodnota(
        ikona: Lucide.gauge,
        nazev: 'Tlak',
        doplnek: switch (p.tendenceTlaku) {
          null => null,
          > 1 => 'Stoupá',
          < -1 => 'Klesá',
          _ => 'Stálý',
        },
        hodnota: a.tlak == null ? null : '${NumberFormat('#,##0', 'cs').format(a.tlak!.round())} hPa',
      ),
      _Hodnota(
        ikona: Lucide.cloudRain,
        nazev: 'Srážky za 12\u00a0h',
        doplnek: prvni == null ? 'Beze srážek' : 'Od ${hodina(prvni.cas)}',
        hodnota: '${milimetry(dvanact.fold(0.0, (s, h) => s + h.srazky))} mm',
      ),
      _Hodnota(ikona: Lucide.droplet, nazev: 'Vlhkost', hodnota: a.vlhkost == null ? null : '${a.vlhkost!.round()} %'),
      _Hodnota(
        ikona: Lucide.cloud,
        nazev: 'Oblačnost',
        hodnota: a.oblacnost == null ? null : '${a.oblacnost!.round()} %',
      ),
    ];
  }
}

class _Teplota extends StatelessWidget {
  const _Teplota(this.p);

  final MeteoPredpoved p;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final a = p.aktualni;
    final den = [a.teplota, ...p.hodiny.take(24).map((h) => h.teplota)].where((t) => !t.isNaN);
    final tlumeny = Rozmery.poznamka.copyWith(fontSize: 14, color: barvy.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(ikonaPocasi(a.kod), size: Rozmery.of(context).ikona(20), color: barvy.onSurface),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('${stupne(a.teplota)} °C', style: Rozmery.hodnota),
                    Text(
                      popisPocasi(a.kod),
                      style: Rozmery.polozka.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text('Pocitově ${stupne(a.pocitova)} °C', style: tlumeny),
              if (den.isNotEmpty)
                Text('Min. ${stupne(den.reduce(math.min))}° · Max. ${stupne(den.reduce(math.max))}°', style: tlumeny),
            ],
          ),
        ],
      ),
    );
  }
}

class _Vitr extends StatelessWidget {
  const _Vitr(this.a);

  final MeteoHodina a;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    final tlumeny = Rozmery.poznamka.copyWith(fontSize: 14, color: barvy.onSurfaceVariant);
    final smer = smerSipky(a.vitr, a.smer);
    return Panel(
      padding: EdgeInsets.symmetric(vertical: r.uzke ? 12 : 16, horizontal: r.uzke ? 10 : 13),
      child: Row(
        children: [
          Kompas(smer: smer),
          SizedBox(width: r.uzke ? 10 : 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${silaVetru(a.vitr)}${smer == null ? '' : ' ${zeStrany(smer)}'}', style: tlumeny),
                Text.rich(
                  TextSpan(
                    text: metryZaSekundu(a.vitr),
                    children: [TextSpan(text: ' m/s', style: tlumeny.copyWith(fontSize: 15))],
                  ),
                  style: Rozmery.hodnota.copyWith(fontSize: 25),
                ),
                Text('Nárazy ${metryZaSekundu(a.narazy)} m/s', style: tlumeny),
                const SizedBox(height: 7),
                Text(
                  smer != null
                      ? 'Pach ${kamNesePach(smer)}'
                      : a.vitr < bezvetri
                      ? 'Pach se drží na místě'
                      : 'Směr větru není známý',
                  style: Rozmery.text.copyWith(fontSize: 14, fontWeight: FontWeight.w700, color: barvy.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Řádek s hodnotou zarovnanou vpravo.
class _Hodnota extends StatelessWidget {
  const _Hodnota({required this.ikona, required this.nazev, required this.hodnota, this.doplnek});

  final IconData ikona;
  final String nazev;

  /// Null = údaj není dostupný.
  final String? hodnota;
  final String? doplnek;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: barvy.outlineVariant)),
        ),
        child: Row(
          children: [
            Icon(ikona, size: Rozmery.of(context).ikona(20), color: barvy.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nazev, style: Rozmery.polozka),
                  if (doplnek != null) Text(doplnek!, style: Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .45),
              child: Text(
                hodnota ?? 'Údaj není dostupný',
                textAlign: TextAlign.end,
                style: hodnota == null
                    ? Rozmery.poznamka.copyWith(color: barvy.onSurfaceVariant)
                    : Rozmery.text.copyWith(fontSize: 19, height: 1.3, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
