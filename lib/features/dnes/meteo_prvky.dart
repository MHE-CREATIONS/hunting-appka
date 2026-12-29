/// Společné části obrazovek s počasím: zápis hodnot, ikony, stav dat
/// a hlášení, když předpověď chybí nebo je stará.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/cas.dart';
import '../../core/poloha.dart';
import '../../data/meteo/meteo.dart';
import '../../data/meteo/meteo_mista.dart';
import '../../widgets/lucide.dart';
import '../../widgets/obrazovka.dart';
import 'meteo_mista_vyber.dart';

/// Vysvětlivky k počasí pro nápovědu.
const meteoVysvetlivky = [
  'Počasí je pro aktuální polohu telefonu, nebo pro uložené místo. Místo změníte na obrazovce Dnes vlevo nahoře.',
  'Předpověď modelu ICON-D2 Německé meteorologické služby (DWD) s rozlišením 2 km, po 48 hodinách ICON-EU. Data poskytuje Open-Meteo.',
  'Vítr je ve výšce 10 m nad zemí. Šipka ukazuje, kam vítr nese pach. Zkratka (například z JZ) říká, odkud vítr fouká. Místní stáčení větru v lese a údolích model nezachytí.',
  'Tlak je přepočtený na hladinu moře, trend je změna za 3 hodiny.',
  'Svítání a soumrak jsou občanské, slunce je 6° pod obzorem. Časy jsou podle hodin v Česku.',
  'Poslední předpověď zůstane v telefonu, takže ji uvidíte i bez signálu. Obnovíte ji stažením obrazovky dolů.',
];

/// Předpověď k zobrazení, nebo null, když ještě není. Po přepnutí místa drží
/// Riverpod chvíli hodnotu předchozího místa (isReloading), tu ukázat nesmíme.
MeteoPredpoved? predpovedKZobrazeni(AsyncValue<MeteoPredpoved> stav) => stav.isReloading ? null : stav.value;

/// Vynutí nové stažení, i když je uložená předpověď čerstvá.
Future<void> obnovMeteo(WidgetRef ref) async {
  ref.read(meteoVynutitProvider).vynutit();
  ref.invalidate(meteoProvider);
  try {
    await ref.read(meteoProvider.future);
  } on Object {
    // Chybu ukáže [StavMeteo].
  }
}

/// Místo, pro které platí počasí i slunce: uložené, poloha telefonu, nebo střed ČR.
Souradnice sledujMisto(WidgetRef ref) {
  final vybrane = ref.watch(meteoMistaProvider.select((s) => s.vybrane));
  if (vybrane != null) return (lat: vybrane.lat, lon: vybrane.lon);
  return ref.watch(posledniPolohaProvider).value ?? stredCR;
}

/// Název místa pro popisky, například „Moje poloha“.
String sledujNazevMista(WidgetRef ref) {
  final vybrane = ref.watch(meteoMistaProvider.select((s) => s.vybrane));
  if (vybrane != null) return vybrane.nazev;
  return ref.watch(posledniPolohaProvider).value == null ? 'Střed ČR' : 'Moje poloha';
}

/// Hlášení nad počasím: načítání, výpadek, stará data nebo nepovolená poloha.
/// Když je všechno v pořádku, nezabírá místo.
class StavMeteo extends ConsumerWidget {
  const StavMeteo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stav = ref.watch(meteoProvider);
    final p = predpovedKZobrazeni(stav);
    final poloha = ref.watch(posledniPolohaProvider);
    final bezPolohy =
        ref.watch(meteoMistaProvider.select((s) => s.vybraneId)) == null && !poloha.isLoading && poloha.value == null;
    final casti = [
      if (p == null && stav.hasError && !stav.isLoading)
        Hlaseni(
          text: 'Údaj není dostupný',
          podrobnost: 'Předpověď se nepodařilo stáhnout.',
          akce: 'Zkusit znovu',
          onAkce: () => obnovMeteo(ref),
        )
      else if (p == null)
        const SizedBox(height: 64, child: Center(child: CircularProgressIndicator()))
      else if (p.stav == StavPredpovedi.bezSpojeni)
        Hlaseni(
          text: 'Údaje nejsou aktuální',
          podrobnost: 'Staženo ${kdyStazeno(p.stazeno, ref.watch(hodinyProvider)())}',
          akce: 'Zkusit znovu',
          onAkce: () => obnovMeteo(ref),
        ),
      if (bezPolohy)
        Hlaseni(
          ikona: Lucide.mapPin,
          text: 'Poloha není dostupná',
          podrobnost: 'Údaje platí pro střed ČR.',
          akce: 'Vybrat místo',
          onAkce: () => vyberMista(context, ref),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final c in casti) Padding(padding: const EdgeInsets.only(bottom: 12), child: c)],
    );
  }
}

/// „v 1:05“, u jiného dne „28. 12. v 1:05“.
String kdyStazeno(DateTime stazeno, DateTime ted) {
  final c = ceskyCas(stazeno);
  return DateFormat(ceskyDen(stazeno) == ceskyDen(ted) ? "'v'\u00a0H:mm" : "d.\u00a0M. 'v'\u00a0H:mm", 'cs').format(c);
}

/// Teplota na celé stupně se správným minusem, nikdy „−0“.
String stupne(double? v) => v == null || v.isNaN ? '–' : '${v.round()}'.replaceFirst('-', '−');

/// Rychlost větru v m/s: 2,8, od desítky celé číslo.
String metryZaSekundu(double v) =>
    v.isNaN ? '–' : (v < 9.95 ? v.toStringAsFixed(1).replaceAll('.', ',') : '${v.round()}');

String milimetry(double v) => v < 0.05 ? '0' : v.toStringAsFixed(1).replaceAll('.', ',');

IconData ikonaPocasi(int? kod) => switch (kod) {
  0 || 1 => Lucide.sun,
  2 => Lucide.cloudSun,
  45 || 48 => Lucide.cloudFog,
  51 || 53 || 55 || 56 || 57 => Lucide.cloudDrizzle,
  61 || 63 || 65 || 66 || 67 || 80 || 81 || 82 => Lucide.cloudRain,
  71 || 73 || 75 || 77 || 85 || 86 => Lucide.cloudSnow,
  95 || 96 || 99 => Lucide.cloudLightning,
  _ => Lucide.cloud,
};
