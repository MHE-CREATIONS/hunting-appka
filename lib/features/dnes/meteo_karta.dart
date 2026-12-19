import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/poloha.dart';
import '../../data/meteo/meteo.dart';
import '../../data/meteo/meteo_mista.dart';
import '../../widgets/spolecne.dart';
import 'meteo_mista_vyber.dart';

/// Karta „Počasí a vítr“ na obrazovce Dnes.
class MeteoKarta extends ConsumerWidget {
  const MeteoKarta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stav = ref.watch(meteoProvider);
    final barvy = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.air, color: barvy.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Počasí a vítr',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Obnovit',
                  icon: const Icon(Icons.refresh),
                  onPressed: stav.isLoading ? null : () => obnovMeteo(ref),
                ),
                const InfoTlacitko(
                  nadpis: 'Počasí a vítr',
                  texty: [
                    'Počasí je pro aktuální polohu telefonu, nebo pro uložené místo (čip nahoře). Místo přidáte tlačítkem + nebo na mapě podržením prstu. Podržením čipu místo přejmenujete nebo smažete.',
                    'Předpověď modelu ICON-D2 Německé meteorologické služby (DWD) s rozlišením 2 km, po 48 hodinách ICON-EU. Data poskytuje Open-Meteo.',
                    'Vítr je ve výšce 10 m nad zemí. Šipka ukazuje, kam vítr nese pach. Písmena (např. SZ) říkají, odkud vítr fouká. Rychlost a nárazy jsou v m/s. Místní stáčení větru v lese a údolích model nezachytí.',
                    'Tlak je přepočtený na hladinu moře. Šipka u tlaku je změna za poslední 3 hodiny.',
                    'Poslední stažená předpověď zůstane v telefonu, takže ji uvidíte i bez signálu.',
                  ],
                ),
              ],
            ),
            const Padding(padding: EdgeInsets.only(right: 12), child: MeteoMistaVyber()),
            if (ref.watch(meteoMistaProvider).vybraneId == null && ref.watch(posledniPolohaProvider).value == null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.location_off_outlined, size: 16, color: barvy.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pro střed ČR, poloha není povolená',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: barvy.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: switch (stav) {
                AsyncValue(value: final p?) => _Obsah(p),
                AsyncValue(:final error?, isLoading: false) => _Chyba(error, onZnovu: () => obnovMeteo(ref)),
                AsyncData() => const SizedBox.shrink(),
                _ => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Vynutí nové stažení, i když je uložená předpověď čerstvá.
Future<void> obnovMeteo(WidgetRef ref) async {
  ref.read(meteoVynutitProvider).vynutit();
  ref.invalidate(meteoProvider);
  try {
    await ref.read(meteoProvider.future);
  } on Object {
    // Chybu ukáže karta.
  }
}

class _Chyba extends StatelessWidget {
  const _Chyba(this.chyba, {required this.onZnovu});

  final Object chyba;
  final VoidCallback onZnovu;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(Icons.cloud_off, color: barvy.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Předpověď se nepodařilo stáhnout. Zkontrolujte připojení.',
              style: TextStyle(color: barvy.onSurfaceVariant, fontSize: 15),
            ),
          ),
          TextButton(onPressed: onZnovu, child: const Text('Znovu')),
        ],
      ),
    );
  }
}

class _Obsah extends StatelessWidget {
  const _Obsah(this.p);

  final MeteoPredpoved p;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final a = p.aktualni;
    final cas = DateFormat.Hm('cs');
    final tendence = p.tendenceTlaku;
    final staraHodin = DateTime.now().difference(p.stazeno).inHours;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            VelkeCislo('${a.teplota.round()}°', velikost: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(ikonaPocasi(a.kod), color: barvy.onSurface),
                      const SizedBox(width: 6),
                      Flexible(child: Text(popisPocasi(a.kod), style: text.titleMedium)),
                    ],
                  ),
                  if (a.pocitova != null)
                    Text(
                      'Pocitově ${a.pocitova!.round()}°',
                      style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            SipkaVetru(smer: a.smer, velikost: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${svetovaStrana(a.smer)}  ${_ms(a.vitr)} m/s',
                    style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'nárazy ${_ms(a.narazy)} m/s · ${a.smer.round()}°',
                    style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            if (a.tlak != null)
              _Udaj(
                Icons.speed,
                '${a.tlak!.round()} hPa',
                pripona: tendence == null
                    ? null
                    : Icon(
                        tendence > 1
                            ? Icons.trending_up
                            : tendence < -1
                            ? Icons.trending_down
                            : Icons.trending_flat,
                        size: 18,
                        color: barvy.onSurfaceVariant,
                        semanticLabel: 'změna za 3 h ${tendence.toStringAsFixed(1)} hPa',
                      ),
              ),
            if (a.vlhkost != null) _Udaj(Icons.water_drop_outlined, '${a.vlhkost!.round()} %'),
            if (a.oblacnost != null) _Udaj(Icons.cloud_outlined, '${a.oblacnost!.round()} %'),
            _Udaj(Icons.umbrella_outlined, '${_mm(_srazky12h())} mm / 12 h'),
          ],
        ),
        const SizedBox(height: 16),
        HodinovyPruh(hodiny: p.hodiny),
        const SizedBox(height: 8),
        Row(
          children: [
            if (p.zMezipameti) ...[Icon(Icons.cloud_off, size: 16, color: barvy.error), const SizedBox(width: 6)],
            Expanded(
              child: Text(
                p.zMezipameti
                    ? 'Bez spojení · uloženo ${_kdy(p.stazeno, cas)}${staraHodin >= 6 ? ' (staré)' : ''}'
                    : 'Aktualizováno ${cas.format(p.stazeno.toLocal())}',
                style: text.bodySmall?.copyWith(color: p.zMezipameti ? barvy.error : barvy.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ],
    );
  }

  double _srazky12h() => p.hodiny.take(12).fold(0.0, (s, h) => s + h.srazky);

  static String _kdy(DateTime d, DateFormat cas) {
    final l = d.toLocal();
    final dnes = DateTime.now();
    final stejnyDen = l.year == dnes.year && l.month == dnes.month && l.day == dnes.day;
    return stejnyDen ? cas.format(l) : DateFormat('d. M. H:mm', 'cs').format(l);
  }
}

String _ms(double v) => v < 10 ? v.toStringAsFixed(1).replaceAll('.', ',') : v.round().toString();
String _mm(double v) => v == 0 ? '0' : v.toStringAsFixed(1).replaceAll('.', ',');

class _Udaj extends StatelessWidget {
  const _Udaj(this.ikona, this.hodnota, {this.pripona});

  final IconData ikona;
  final String hodnota;
  final Widget? pripona;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikona, size: 20, color: barvy.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(hodnota, style: Theme.of(context).textTheme.bodyLarge),
        if (pripona != null) ...[const SizedBox(width: 2), pripona!],
      ],
    );
  }
}

/// Šipka po větru: ukazuje, kam vítr nese pach (opačně než „odkud fouká“).
class SipkaVetru extends StatelessWidget {
  const SipkaVetru({super.key, required this.smer, this.velikost = 24, this.barva});

  final double smer;
  final double velikost;
  final Color? barva;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: (smer + 180) * math.pi / 180,
    child: Icon(
      Icons.navigation,
      size: velikost,
      color: barva ?? Theme.of(context).colorScheme.primary,
      semanticLabel: 'vítr od ${svetovaStrana(smer)}',
    ),
  );
}

/// Vodorovně posuvný přehled po hodinách.
class HodinovyPruh extends StatelessWidget {
  const HodinovyPruh({super.key, required this.hodiny});

  final List<MeteoHodina> hodiny;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hod = DateFormat.H('cs');
    final den = DateFormat.E('cs');
    final meritko = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: 60 + 100 * meritko,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hodiny.length,
        separatorBuilder: (_, _) => const SizedBox(width: 4),
        itemBuilder: (context, i) {
          final h = hodiny[i];
          final l = h.cas.toLocal();
          final pulnoc = l.hour == 0;
          return Container(
            width: 46 + 10 * meritko,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: i == 0 ? barvy.primary.withValues(alpha: 0.12) : null,
              borderRadius: BorderRadius.circular(10),
              border: pulnoc ? Border(left: BorderSide(color: barvy.outlineVariant)) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pulnoc ? den.format(l) : '${hod.format(l)}h',
                  style: text.labelMedium?.copyWith(
                    color: pulnoc ? barvy.primary : barvy.onSurfaceVariant,
                    fontWeight: pulnoc ? FontWeight.w700 : null,
                  ),
                ),
                Icon(ikonaPocasi(h.kod), size: 20),
                Text('${h.teplota.round()}°', style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                SipkaVetru(smer: h.smer, velikost: 18),
                Text(_ms(h.vitr), style: text.labelMedium),
                Text(h.srazky >= 0.1 ? _mm(h.srazky) : ' ', style: text.labelSmall?.copyWith(color: barvy.tertiary)),
              ],
            ),
          );
        },
      ),
    );
  }
}

IconData ikonaPocasi(int? kod) => switch (kod) {
  0 || 1 => Icons.wb_sunny_outlined,
  2 => Icons.wb_cloudy_outlined,
  3 => Icons.cloud_outlined,
  45 || 48 => Icons.foggy,
  51 || 53 || 55 || 56 || 57 || 61 || 63 || 65 || 66 || 67 || 80 || 81 || 82 => Icons.water_drop_outlined,
  71 || 73 || 75 || 77 || 85 || 86 => Icons.ac_unit,
  95 || 96 || 99 => Icons.thunderstorm_outlined,
  _ => Icons.cloud_outlined,
};
