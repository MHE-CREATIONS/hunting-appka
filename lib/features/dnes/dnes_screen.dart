import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cas.dart';
import '../../core/svetlo.dart';
import '../../data/kalendar_lovu.dart';
import '../../data/meteo/meteo.dart';
import '../../data/meteo/meteo_popisy.dart';
import '../../theme/rozmery.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'datum_v_zahlavi.dart';
import 'meteo_mista_vyber.dart';
import 'meteo_prvky.dart';
import 'slunecni_casy.dart';
import 'vitr.dart';

/// Hodiny obrazovky. Tikají po minutách, a když je otevřená jiná záložka
/// ([TickerMode] je vypnutý), stojí, aby zbytečně nebraly baterii.
mixin TikaPoMinutach<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  Timer? _hodiny;
  late DateTime ted;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hodiny?.cancel();
    _hodiny = null;
    ted = ref.read(hodinyProvider)();
    if (!TickerMode.valuesOf(context).enabled) return;
    _hodiny = Timer.periodic(const Duration(seconds: 10), (_) {
      final nyni = ref.read(hodinyProvider)();
      if (nyni.minute != ted.minute || nyni.difference(ted).inMinutes != 0) setState(() => ted = nyni);
    });
  }

  @override
  void dispose() {
    _hodiny?.cancel();
    super.dispose();
  }
}

/// Přehled na dnešek: kam jde pach, kdy se změní světlo a kolik druhů je
/// v době lovu. Podrobnosti jsou o obrazovku dál.
///
/// Slunce a doby lovu se počítají v telefonu, takže jsou vidět hned. Počasí se
/// doplní, jakmile dorazí.
class DnesScreen extends ConsumerStatefulWidget {
  const DnesScreen({super.key});

  @override
  ConsumerState<DnesScreen> createState() => _DnesScreenState();
}

class _DnesScreenState extends ConsumerState<DnesScreen> with TikaPoMinutach {
  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final misto = sledujMisto(ref);
    final p = predpovedKZobrazeni(ref.watch(meteoProvider));
    final svetlo = svetloK(ted, misto.lat, misto.lon);
    final datum = DateFormat('EEEE d. MMMM', 'cs').format(ceskyCas(ted));

    return Obrazovka(
      nadpis: 'Dnes',
      vlevo: const MistoTlacitko(),
      onInfo: () => ukazVysvetlivky(context),
      onObnovit: () => obnovMeteo(ref),
      children: [
        Text(
          datum[0].toUpperCase() + datum.substring(1),
          style: Rozmery.polozka.copyWith(color: barvy.onSurfaceVariant),
        ),
        if (p != null) _RadekPocasi(p),
        if (p == null) const SizedBox(height: 12),
        const StavMeteo(),
        if (p != null) _KartaVetru(p),
        Dotyk(
          onTap: () => context.go('/dnes/slunce-mesic'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Column(
              children: [
                NadpisSvetla(svetlo, sipka: true),
                const SizedBox(height: 15),
                SlunecniCasyRadek(svetlo: svetlo),
              ],
            ),
          ),
        ),
        RadekOdkazu(
          ikona: Lucide.calendarDays,
          text: 'Doby lovu',
          udaj: 'V době lovu ${druhuVDobe(ceskyDen(ted))} z ${druhyLovu.length}',
          dulezity: true,
          onTap: () => context.go('/dnes/doby-lovu'),
        ),
        RadekOdkazu(
          ikona: Lucide.clock,
          text: 'Předpověď',
          udaj: '48 hodin',
          onTap: () => context.go('/dnes/predpoved'),
        ),
        RadekOdkazu(ikona: Lucide.gauge, text: 'Podrobnosti počasí', onTap: () => context.go('/dnes/pocasi')),
      ],
    );
  }
}

/// Ikona a odpočet k nejbližší změně světla.
class NadpisSvetla extends StatelessWidget {
  const NadpisSvetla(this.svetlo, {super.key, this.sipka = false});

  final Svetlo svetlo;
  final bool sipka;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    return Row(
      children: [
        Icon(Lucide.sunrise, size: r.ikona(20), color: barvy.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(svetlo.popis, style: Rozmery.polozka.copyWith(fontWeight: FontWeight.w700)),
        ),
        if (sipka) Icon(Lucide.chevronRight, size: r.ikona(16), color: barvy.onSurfaceVariant),
      ],
    );
  }
}

class _RadekPocasi extends StatelessWidget {
  const _RadekPocasi(this.p);

  final MeteoPredpoved p;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    return Dotyk(
      onTap: () => context.go('/dnes/pocasi'),
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 15),
        child: Row(
          children: [
            Icon(ikonaPocasi(p.aktualni.kod), size: r.ikona(28), color: barvy.onSurface),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${stupne(p.aktualni.teplota)} °C', style: Rozmery.hodnota),
                  Text(popisPocasi(p.aktualni.kod), style: Rozmery.polozka.copyWith(fontSize: 17)),
                ],
              ),
            ),
            Icon(Lucide.chevronRight, size: r.ikona(16), color: barvy.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// Jediná výrazná karta obrazovky: kam jde pach a odkud fouká.
class _KartaVetru extends StatelessWidget {
  const _KartaVetru(this.p);

  final MeteoPredpoved p;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final r = Rozmery.of(context);
    final a = p.aktualni;
    final smer = smerSipky(a.vitr, a.smer);
    return Panel(
      onTap: () => context.go('/dnes/pocasi'),
      padding: EdgeInsets.symmetric(vertical: r.uzke ? 12 : 16, horizontal: r.uzke ? 10 : 13),
      child: Row(
        children: [
          Kompas(smer: smer),
          SizedBox(width: r.uzke ? 10 : 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nadpisPachu(a),
                  style: Rozmery.polozka.copyWith(
                    fontSize: r.uzke ? 15 : 17,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  popisVetru(a),
                  style: Rozmery.poznamka.copyWith(fontSize: r.uzke ? 13 : 14, color: barvy.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Lucide.chevronRight, size: r.ikona(16), color: barvy.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// „Pach na severovýchod“, nebo proč směr neznáme.
String nadpisPachu(MeteoHodina h) {
  if (h.vitr < bezvetri) return 'Bezvětří, pach se drží na místě';
  final smer = smerSipky(h.vitr, h.smer);
  return smer == null ? 'Směr větru není známý' : 'Pach ${kamNesePach(smer)}';
}

/// „Vítr z JZ · 2,8 m/s“
String popisVetru(MeteoHodina h) {
  if (h.vitr.isNaN) return 'Údaj není dostupný';
  final smer = smerSipky(h.vitr, h.smer);
  return 'Vítr${smer == null ? '' : ' ${zeStranyZkratkou(smer)}'} · ${metryZaSekundu(h.vitr)} m/s';
}
