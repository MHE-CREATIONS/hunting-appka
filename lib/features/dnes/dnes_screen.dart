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
import '../doby_lovu/druh_radek.dart' show KonecLovu, textDnes;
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
                  const SizedBox(height: 8),
                  const LegendaKategorii(),
                  const SizedBox(height: 12),
                  for (final s in SkupinaZvere.values)
                    if ({
                          for (final e in druhyDnes.entries)
                            if (e.value.first.skupina == s) e.key: e.value,
                        }
                        case final druhy when druhy.isNotEmpty)
                      _SkupinaDnes(key: ValueKey(s), skupina: s, druhy: druhy, den: _ted),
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

/// Skupina zvěře v bloku „Dnes lze lovit“, rozbalí se klepnutím.
class _SkupinaDnes extends StatefulWidget {
  const _SkupinaDnes({super.key, required this.skupina, required this.druhy, required this.den});

  final SkupinaZvere skupina;
  final Map<String, List<DobaLovu>> druhy;
  final DateTime den;

  @override
  State<_SkupinaDnes> createState() => _SkupinaDnesState();
}

class _SkupinaDnesState extends State<_SkupinaDnes> {
  late bool _otevrena = widget.skupina == SkupinaZvere.sparkata;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: barvy.outlineVariant),
        Semantics(
          button: true,
          expanded: _otevrena,
          child: InkWell(
            onTap: () => setState(() => _otevrena = !_otevrena),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.skupina.nazev,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text('${widget.druhy.length}', style: TextStyle(fontSize: 15, color: barvy.onSurfaceVariant)),
                  const SizedBox(width: 4),
                  Icon(_otevrena ? Icons.expand_less : Icons.expand_more, color: barvy.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
        if (_otevrena) ...[
          for (final MapEntry(key: druh, value: pravidla) in widget.druhy.entries)
            _DruhDnes(druh: druh, pravidla: pravidla, den: widget.den),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

/// Kompaktní řádek druhu: silueta, název a tři pevné sloupce ♂, ♀ a mládě.
/// Svítí kategorie, které se dnes smí lovit. Bez kategorií je vpravo datum konce.
class _DruhDnes extends StatelessWidget {
  const _DruhDnes({required this.druh, required this.pravidla, required this.den});

  final String druh;
  final List<DobaLovu> pravidla;
  final DateTime den;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final kategorie = {for (final p in pravidla) ...p.ikonyKategorii};
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          IkonaDruhu(druh, velikost: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(druh, style: const TextStyle(fontSize: 16)),
                KonecLovu(pravidla: pravidla, den: den),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (kategorie.isEmpty)
            Text(
              textDnes(pravidla.first, den),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: barvy.primary),
            )
          else
            for (final k in [KategorieLovu.samec, KategorieLovu.samice, KategorieLovu.mlade])
              SizedBox(
                width: 28,
                child: Icon(
                  k.ikona,
                  size: 22,
                  color: kategorie.contains(k) ? barvy.primary : barvy.onSurfaceVariant.withValues(alpha: 0.3),
                  semanticLabel: '${k.nazev}: ${kategorie.contains(k) ? 'lze lovit' : 'nelze lovit'}',
                ),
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
