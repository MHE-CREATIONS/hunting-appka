import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../data/barvy_honiteb.dart';
import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../theme/motivy.dart';
import '../../widgets/spolecne.dart';
import '../mapa/honitba_sheet.dart';
import '../mapa/mapa_stav.dart';
import 'hledat_honitbu.dart';

/// Moje honitby uložené v telefonu (hranice z NLI, dostupné i offline).
class HonitbyScreen extends ConsumerWidget {
  const HonitbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Honitby'),
        actions: const [
          InfoTlacitko(
            nadpis: 'Honitby',
            texty: [
              'Honitbu najdete podle názvu nebo kódu, nebo na mapě klepnete dovnitř honitby a zvolíte Uložit jako '
                  'moji honitbu. Přesná hranice, výměra a uživatel honitby se stáhnou z NLI a uloží do telefonu.',
              'Každá honitba má vlastní barvu hranice. Společná hranice dvou honiteb se kreslí přerušovaně v obou '
                  'barvách.',
              'Zdroj: Národní lesnický institut. Zakreslení předávají obce s rozšířenou působností, NLI neručí za '
                  'úplnost a zobrazení není právně závazné.',
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => hledatHonitbu(context),
        icon: const Icon(Icons.search),
        label: const Text('Najít honitbu'),
      ),
      body: CastObrazovky(
        ref.watch(honitbyProvider),
        obsah: (honitby) => honitby.isEmpty
            ? const PrazdnyStav(
                ikona: Icons.forest_outlined,
                text: 'Zatím nemáte uloženou honitbu.\nNajděte ji podle názvu nebo kódu.',
              )
            : ListView(
                padding: Mezery.obrazovkaSFab,
                children: [
                  for (final h in honitby)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HonitbaKarta(h, vsechny: honitby),
                    ),
                ],
              ),
      ),
    );
  }
}

class _HonitbaKarta extends ConsumerWidget {
  const _HonitbaKarta(this.h, {required this.vsechny});

  final Honitba h;
  final List<Honitba> vsechny;

  Future<void> _smaz(BuildContext context, WidgetRef ref) async {
    final ano = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Smazat honitbu ${h.nazev}?'),
        content: const Text('Zmizí z mapy. Zařízení a místa v ní zůstanou.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Zrušit')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Smazat')),
        ],
      ),
    );
    if (ano ?? false) await ref.read(databazeProvider).smazHonitbu(h.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final barva = barvaHonitby(h, vsechny);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 40,
                  decoration: BoxDecoration(color: barva, borderRadius: Zaobleni.drobny),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.nazev, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        [if (h.kod != null) h.kod!, if (h.vymeraHa != null) formatHa(h.vymeraHa)].join(' · '),
                        style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Další volby',
                  onSelected: (v) => switch (v) {
                    'kontakty' => ukazUlozenouHonitbu(context, h),
                    'uzivatel' => upravUzivateleHonitby(context, ref, h),
                    _ => _smaz(context, ref),
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'kontakty', child: Text('Kontakty')),
                    PopupMenuItem(value: 'uzivatel', child: Text('Údaje uživatele honitby')),
                    PopupMenuItem(value: 'smazat', child: Text('Smazat honitbu')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            VolbaBarvyHonitby(h: h, vsechny: vsechny),
            if (h.hraniceGeojson != null)
              TextButton.icon(
                onPressed: () {
                  ref.read(cilMapyProvider.notifier).ukaz(h.tvar!.obalka);
                  context.go('/mapa');
                },
                icon: const Icon(Icons.map_outlined),
                label: const Text('Ukázat na mapě'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Údaje uživatele honitby (objednavatel vyšetření na SVÚ).
Future<void> upravUzivateleHonitby(BuildContext context, WidgetRef ref, Honitba h) async {
  final pole = <String, TextEditingController>{
    'Jméno nebo název uživatele': TextEditingController(text: h.uzivatelNazev),
    'Adresa': TextEditingController(text: h.uzivatelAdresa),
    'PSČ': TextEditingController(text: h.uzivatelPsc),
    'IČ': TextEditingController(text: h.uzivatelIc),
    'DIČ': TextEditingController(text: h.uzivatelDic),
    'Telefon': TextEditingController(text: h.uzivatelTelefon),
    'E-mail': TextEditingController(text: h.uzivatelEmail),
    'Okres': TextEditingController(text: h.okres),
    'Číslo honitby (CZ)': TextEditingController(text: h.kod),
  };
  final ulozit = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Uživatel honitby ${h.nazev}', style: Theme.of(c).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('Použije se v objednávce vyšetření pro SVÚ.', style: Theme.of(c).textTheme.bodyMedium),
              for (final MapEntry(key: popis, value: ovladac) in pole.entries)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextField(
                    controller: ovladac,
                    decoration: InputDecoration(labelText: popis),
                  ),
                ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Uložit')),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (ulozit ?? false) {
    final v = pole.values.map(textNeboNull).toList();
    await ref
        .read(databazeProvider)
        .upravHonitbu(
          h.id,
          HonitbyCompanion(
            uzivatelNazev: Value(v[0]),
            uzivatelAdresa: Value(v[1]),
            uzivatelPsc: Value(v[2]),
            uzivatelIc: Value(v[3]),
            uzivatelDic: Value(v[4]),
            uzivatelTelefon: Value(v[5]),
            uzivatelEmail: Value(v[6]),
            okres: Value(v[7]),
            kod: Value(v[8]),
          ),
        );
  }
  for (final c in pole.values) {
    c.dispose();
  }
}
