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

/// Přehled na dnešek: počasí a vítr, slunce a soumrak, měsíc a co se dnes
/// smí lovit.
///
/// Slunce, měsíc a doby lovu se počítají v telefonu, takže jsou vidět hned.
/// Počasí má vlastní data ([meteoProvider]) a doplní se, jakmile dorazí.
class DnesScreen extends ConsumerStatefulWidget {
  const DnesScreen({super.key});

  @override
  ConsumerState<DnesScreen> createState() => _DnesScreenState();
}

class _DnesScreenState extends ConsumerState<DnesScreen> {
  Timer? _hodiny;
  DateTime _ted = DateTime.now();

  /// Časy na obrazovce běží po minutách. Když je otevřená jiná záložka,
  /// [TickerMode] je vypnutý a hodiny stojí, aby zbytečně nebraly baterii.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hodiny?.cancel();
    _hodiny = null;
    if (!TickerMode.valuesOf(context).enabled) return;
    _ted = DateTime.now();
    _hodiny = Timer.periodic(const Duration(seconds: 10), (_) {
      final ted = DateTime.now();
      if (ted.minute != _ted.minute || ted.hour != _ted.hour) setState(() => _ted = ted);
    });
  }

  @override
  void dispose() {
    _hodiny?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vybrane = ref.watch(meteoMistaProvider.select((s) => s.vybrane));
    final Souradnice misto = vybrane != null
        ? (lat: vybrane.lat, lon: vybrane.lon)
        : ref.watch(posledniPolohaProvider).value ?? stredCR;
    const mezera = SizedBox(height: 12);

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
            mezera,
            const MeteoDlazdice(),
            mezera,
            _SlunceBlok(ted: _ted, misto: misto),
            mezera,
            _MesicBlok(ted: _ted, misto: misto),
            mezera,
            _LzeLovitBlok(den: _ted),
          ],
        ),
      ),
    );
  }
}

/// Čas ve dne, např. 7:58. Pomlčka = událost ten den nenastane.
String _hodina(DateTime? d) => d == null ? '–' : DateFormat.Hm('cs').format(d.toLocal());

class _SlunceBlok extends StatelessWidget {
  const _SlunceBlok({required this.ted, required this.misto});

  final DateTime ted;
  final Souradnice misto;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final slunce = vypoctiSlunce(ted, misto.lat, misto.lon);
    final (popisHlavni, hlavniCas) = _dalsiUdalost(slunce);
    final zbyva = hlavniCas?.toLocal().difference(ted);
    return Blok(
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
          SlunecniKrivka(ted: ted, lat: misto.lat, lon: misto.lon, vychod: slunce.vychod, zapad: slunce.zapad),
          const SizedBox(height: 12),
          Row(
            children: [
              _Cas('Svítání', _hodina(slunce.obcanskyUsvit)),
              _Cas('Východ', _hodina(slunce.vychod)),
              _Cas('Západ', _hodina(slunce.zapad)),
              _Cas('Soumrak', _hodina(slunce.obcanskySoumrak), zvyraznit: true),
            ],
          ),
        ],
      ),
    );
  }

  /// Nejbližší důležitá událost: východ, západ nebo konec soumraku.
  (String, DateTime?) _dalsiUdalost(SlunecniCasy s) {
    final tedUtc = ted.toUtc();
    for (final (nazev, cas) in [('Východ', s.vychod), ('Západ', s.zapad), ('Soumrak', s.obcanskySoumrak)]) {
      if (cas != null && tedUtc.isBefore(cas)) return (nazev, cas);
    }
    return ('Východ', vypoctiSlunce(ted.add(const Duration(days: 1)), misto.lat, misto.lon).vychod);
  }

  static String _delka(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return h > 0 ? '$h h $m min' : '$m min';
  }
}

class _MesicBlok extends StatelessWidget {
  const _MesicBlok({required this.ted, required this.misto});

  final DateTime ted;
  final Souradnice misto;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final mesic = osvetleniMesice(ted);
    final casyM = casyMesice(ted, misto.lat, misto.lon);
    return Blok(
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
                    Text(mesic.nazevFaze.nazev, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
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
              children: [
                _Cas('Východ', _hodina(casyM.vychod)),
                _Cas('Západ', _hodina(casyM.zapad)),
                const Spacer(flex: 2),
              ],
            ),
        ],
      ),
    );
  }
}

/// Co se dnes smí lovit v běžné honitbě, po skupinách zvěře.
class _LzeLovitBlok extends StatelessWidget {
  const _LzeLovitBlok({required this.den});

  final DateTime den;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final druhyDnes = poDruzich(lzeLovitDnes(den));
    return Blok(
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
              _SkupinaDnes(key: ValueKey(s), skupina: s, druhy: druhy, den: den),
        ],
      ),
    );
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
