import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/astro/mesic.dart';
import '../../core/astro/slunce.dart';
import '../../core/poloha.dart';
import '../../data/doby_lovu.dart';
import '../../widgets/spolecne.dart';
import 'astro_grafy.dart';

/// Přehled na dnešek: slunce a soumrak, měsíc, co se dnes smí lovit,
/// později počasí a vítr.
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
    final poloha = ref.watch(posledniPolohaProvider).value;
    final misto = poloha ?? stredCR;
    final slunce = vypoctiSlunce(_ted, misto.lat, misto.lon);
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final cas = DateFormat.Hm('cs');
    String f(DateTime? d) => d == null ? '–' : cas.format(d.toLocal());

    final mesic = osvetleniMesice(_ted);
    final casyM = casyMesice(_ted, misto.lat, misto.lon);
    final druhyDnes = {for (final p in lzeLovitDnes(_ted)) p.druh}.toList();

    final (popisHlavni, hlavniCas) = _dalsiUdalost(slunce);
    final zbyva = hlavniCas?.toLocal().difference(_ted);

    return Scaffold(
      appBar: AppBar(title: Text(DateFormat('EEEE d. MMMM', 'cs').format(_ted))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Karta(
            nadpis: 'Slunce',
            ikona: Icons.wb_twilight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(popisHlavni, style: text.bodyLarge?.copyWith(color: barvy.onSurfaceVariant)),
                const SizedBox(height: 4),
                VelkeCislo(f(hlavniCas), velikost: 72),
                if (zbyva != null && !zbyva.isNegative)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('za ${_delka(zbyva)}', style: text.bodyLarge),
                  ),
                const SizedBox(height: 16),
                SlunecniKrivka(ted: _ted, lat: misto.lat, lon: misto.lon, vychod: slunce.vychod, zapad: slunce.zapad),
                const SizedBox(height: 12),
                _Radek('Občanské svítání', f(slunce.obcanskyUsvit)),
                _Radek('Východ slunce', f(slunce.vychod)),
                _Radek('Západ slunce', f(slunce.zapad)),
                _Radek('Konec občanského soumraku', f(slunce.obcanskySoumrak)),
                const SizedBox(height: 8),
                Text(
                  poloha == null
                      ? 'Počítáno pro střed ČR. Po povolení polohy se časy upřesní pro vaše místo.'
                      : 'Počítáno pro vaši polohu.',
                  style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Karta(
            nadpis: 'Počasí a vítr',
            ikona: Icons.air,
            child: Pripravujeme('Hodinová předpověď, směr a nárazy větru a tlak přibudou v modulu Meteo.'),
          ),
          const SizedBox(height: 12),
          Karta(
            nadpis: 'Měsíc',
            ikona: Icons.nightlight_outlined,
            child: Row(
              children: [
                MesicniKotouc(osvetleni: mesic),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mesic.nazevFaze.nazev, style: text.titleMedium),
                      Text(
                        'Osvětleno ${(mesic.osvetleno * 100).round()} %',
                        style: text.bodyLarge?.copyWith(color: barvy.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      if (casyM.staleNad)
                        Text('Celý den nad obzorem', style: text.bodyLarge)
                      else if (casyM.stalePod)
                        Text('Celý den pod obzorem', style: text.bodyLarge)
                      else ...[
                        _Radek('Východ', f(casyM.vychod)),
                        _Radek('Západ', f(casyM.zapad)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Karta(
            nadpis: 'Dnes lze lovit',
            ikona: Icons.event_available,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: 8, runSpacing: 8, children: [for (final d in druhyDnes) Chip(label: Text(d))]),
                const SizedBox(height: 8),
                Text(
                  'V běžné honitbě podle vyhlášky č. 245/2002 Sb. Kategorie, výjimky a celý přehled najdete '
                  'v Dobách lovu.',
                  style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => context.go('/vice/doby-lovu'),
                  icon: const Icon(Icons.chevron_right),
                  label: const Text('Doby lovu'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Nejbližší důležitá událost: východ, západ nebo konec soumraku.
  (String, DateTime?) _dalsiUdalost(SlunecniCasy s) {
    final tedUtc = _ted.toUtc();
    if (s.vychod != null && tedUtc.isBefore(s.vychod!)) return ('Východ slunce', s.vychod);
    if (s.zapad != null && tedUtc.isBefore(s.zapad!)) return ('Západ slunce', s.zapad);
    if (s.obcanskySoumrak != null && tedUtc.isBefore(s.obcanskySoumrak!)) {
      return ('Konec občanského soumraku', s.obcanskySoumrak);
    }
    final misto = ref.read(posledniPolohaProvider).value ?? stredCR;
    final zitra = vypoctiSlunce(_ted.add(const Duration(days: 1)), misto.lat, misto.lon);
    return ('Zítra východ slunce', zitra.vychod);
  }

  static String _delka(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return h > 0 ? '$h h $m min' : '$m min';
  }
}

class _Radek extends StatelessWidget {
  const _Radek(this.popis, this.hodnota);

  final String popis;
  final String hodnota;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(popis, style: Theme.of(context).textTheme.bodyLarge)),
        Text(hodnota, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
