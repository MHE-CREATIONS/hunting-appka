import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/astro/mesic.dart';
import '../../core/astro/slunce.dart';
import '../../core/poloha.dart';
import '../../data/doby_lovu.dart';
import '../../data/meteo/meteo_mista.dart';
import '../../widgets/ikony_zvere.dart';
import '../../widgets/spolecne.dart';
import '../doby_lovu/doby_lovu_screen.dart' show LegendaKategorii, poDruzich;
import 'astro_grafy.dart';
import 'meteo_bloky.dart';

/// Přehled na dnešek: slunce a soumrak, měsíc, co se dnes smí lovit,
/// počasí a vítr.
class DnesScreen extends ConsumerStatefulWidget {
  const DnesScreen({super.key});

  @override
  ConsumerState<DnesScreen> createState() => _DnesScreenState();
}

class _DnesScreenState extends ConsumerState<DnesScreen> {
  late Timer _hodiny;
  DateTime _ted = DateTime.now();

  @override
  void initState() {
    super.initState();
    _hodiny = Timer.periodic(const Duration(seconds: 30), (_) => setState(() => _ted = DateTime.now()));
  }

  @override
  void dispose() {
    _hodiny.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vybrane = ref.watch(meteoMistaProvider.select((s) => s.vybrane));
    final Souradnice misto = vybrane != null
        ? (lat: vybrane.lat, lon: vybrane.lon)
        : ref.watch(posledniPolohaProvider).value ?? stredCR;
    final slunce = vypoctiSlunce(_ted, misto.lat, misto.lon);
    final barvy = Theme.of(context).colorScheme;
    final cas = DateFormat.Hm('cs');
    String f(DateTime? d) => d == null ? '–' : cas.format(d.toLocal());

    final mesic = osvetleniMesice(_ted);
    final casyM = casyMesice(_ted, misto.lat, misto.lon);
    final druhyDnes = poDruzich(lzeLovitDnes(_ted));

    final (popisHlavni, hlavniCas) = _dalsiUdalost(slunce);
    final zbyva = hlavniCas?.toLocal().difference(_ted);

    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('EEEE d. MMMM', 'cs').format(_ted)),
        actions: const [InfoTlacitko(nadpis: 'Počasí a vítr', texty: meteoVysvetlivky)],
      ),
      body: RefreshIndicator(
        onRefresh: () => obnovMeteo(ref),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const MeteoHlavicka(),
            const SizedBox(height: 16),
            const MeteoHodinyBlok(),
            const SizedBox(height: 12),
            const MeteoDlazdice(),
            const SizedBox(height: 12),
            Blok(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NadpisBloku(
                    'Slunce',
                    Icons.wb_twilight,
                    vpravo: zbyva == null || zbyva.isNegative
                        ? null
                        : Text(
                            '$popisHlavni za ${_delka(zbyva)}',
                            style: TextStyle(fontSize: 14, color: barvy.primary, fontWeight: FontWeight.w700),
                          ),
                  ),
                  const SizedBox(height: 12),
                  SlunecniKrivka(ted: _ted, lat: misto.lat, lon: misto.lon, vychod: slunce.vychod, zapad: slunce.zapad),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _Cas('Svítání', f(slunce.obcanskyUsvit)),
                      _Cas('Východ', f(slunce.vychod)),
                      _Cas('Západ', f(slunce.zapad)),
                      _Cas('Soumrak', f(slunce.obcanskySoumrak), zvyraznit: true),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Blok(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const NadpisBloku('Měsíc', Icons.nightlight_outlined),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      MesicniKotouc(osvetleni: mesic, velikost: 64),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mesic.nazevFaze.nazev,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              'Osvětleno ${(mesic.osvetleno * 100).round()} %',
                              style: TextStyle(fontSize: 15, color: barvy.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (casyM.staleNad)
                    Text('Celý den nad obzorem', style: TextStyle(fontSize: 15, color: barvy.onSurfaceVariant))
                  else if (casyM.stalePod)
                    Text('Celý den pod obzorem', style: TextStyle(fontSize: 15, color: barvy.onSurfaceVariant))
                  else
                    Row(
                      children: [_Cas('Východ', f(casyM.vychod)), _Cas('Západ', f(casyM.zapad)), const Spacer(flex: 2)],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Blok(
              onTap: () => context.go('/vice/doby-lovu'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NadpisBloku(
                    'Dnes lze lovit',
                    Icons.event_available,
                    vpravo: Icon(Icons.chevron_right, color: barvy.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  for (final MapEntry(key: druh, value: pravidla) in druhyDnes.entries)
                    _DruhDnes(druh: druh, pravidla: pravidla, den: _ted),
                  const SizedBox(height: 8),
                  const LegendaKategorii(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Nejbližší důležitá událost: východ, západ nebo konec soumraku.
  (String, DateTime?) _dalsiUdalost(SlunecniCasy s) {
    final tedUtc = _ted.toUtc();
    if (s.vychod != null && tedUtc.isBefore(s.vychod!)) return ('Východ', s.vychod);
    if (s.zapad != null && tedUtc.isBefore(s.zapad!)) return ('Západ', s.zapad);
    if (s.obcanskySoumrak != null && tedUtc.isBefore(s.obcanskySoumrak!)) {
      return ('Soumrak', s.obcanskySoumrak);
    }
    final vybrane = ref.read(meteoMistaProvider).vybrane;
    final Souradnice misto = vybrane != null
        ? (lat: vybrane.lat, lon: vybrane.lon)
        : ref.read(posledniPolohaProvider).value ?? stredCR;
    final zitra = vypoctiSlunce(_ted.add(const Duration(days: 1)), misto.lat, misto.lon);
    return ('Východ', zitra.vychod);
  }

  static String _delka(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return h > 0 ? '$h h $m min' : '$m min';
  }
}

/// Kompaktní řádek druhu: silueta, název a ikony povolených kategorií.
class _DruhDnes extends StatelessWidget {
  const _DruhDnes({required this.druh, required this.pravidla, required this.den});

  final String druh;
  final List<DobaLovu> pravidla;
  final DateTime den;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final kategorie = {for (final p in pravidla) p.kategorieLovu};
    final vse = kategorie.contains(KategorieLovu.vse) || kategorie.length >= 3;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          IkonaDruhu(druh, velikost: 28),
          const SizedBox(width: 12),
          Expanded(child: Text(druh, style: Theme.of(context).textTheme.bodyLarge)),
          if (vse)
            Text(
              'vše',
              style: TextStyle(color: barvy.primary, fontWeight: FontWeight.w700),
            )
          else
            for (final k in [KategorieLovu.samec, KategorieLovu.samice, KategorieLovu.mlade])
              if (kategorie.contains(k))
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(k.ikona, size: 22, color: barvy.primary, semanticLabel: k.nazev),
                ),
        ],
      ),
    );
  }
}

/// Čas s krátkým popiskem pod sebou, čtvrtina šířky řádku.
class _Cas extends StatelessWidget {
  const _Cas(this.popis, this.hodnota, {this.zvyraznit = false});

  final String popis;
  final String hodnota;
  final bool zvyraznit;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hodnota,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: zvyraznit ? barvy.primary : barvy.onSurface,
            ),
          ),
          Text(popis, style: TextStyle(fontSize: 13, color: barvy.onSurfaceVariant)),
        ],
      ),
    );
  }
}
