import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo.dart';
import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../widgets/spolecne.dart';
import '../mapa/honitba_sheet.dart';
import '../mapa/mapa_stav.dart';
import 'hledat_honitbu.dart';

/// Moje honitby uložené v telefonu (hranice z NLI, dostupné i offline).
class HonitbyScreen extends ConsumerWidget {
  const HonitbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final honitby = ref.watch(honitbyProvider);
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Honitby')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => hledatHonitbu(context),
              icon: const Icon(Icons.search),
              label: const Text('Najít honitbu podle názvu nebo kódu'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            ),
          ),
          const SizedBox(height: 16),
          for (final h in honitby.value ?? const <Honitba>[]) _HonitbaKarta(h),
          if (honitby.value?.isEmpty ?? false) Text('Zatím nemáte uloženou žádnou honitbu.', style: text.bodyLarge),
          const SizedBox(height: 16),
          Karta(
            nadpis: 'Jak přidat honitbu',
            ikona: Icons.add_location_alt_outlined,
            child: Text(
              'Najděte ji výše podle názvu nebo kódu, nebo na Mapě klepněte dovnitř honitby a zvolte '
              'Uložit jako moji honitbu.\n\n'
              'Přesná hranice, název, kód, výměra a uživatel honitby se stáhnou z NLI a uloží do telefonu.',
              style: text.bodyLarge,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Zdroj: Národní lesnický institut. Zakreslení předávají obce s rozšířenou působností, NLI neručí za '
            'úplnost a zobrazení není právně závazné.',
            style: text.bodyMedium?.copyWith(color: barvy.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _HonitbaKarta extends ConsumerWidget {
  const _HonitbaKarta(this.h);

  final Honitba h;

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
    final tvar = h.hraniceGeojson == null ? null : Polygon.zGeojson(h.hraniceGeojson!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Karta(
        nadpis: h.nazev,
        ikona: Icons.forest_outlined,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [if (h.kod != null) 'Kód ${h.kod}', if (h.vymeraHa != null) formatHa(h.vymeraHa)].join(' · '),
              style: text.bodyLarge,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (tvar != null)
                  FilledButton.tonalIcon(
                    onPressed: () {
                      ref.read(cilMapyProvider.notifier).ukaz(tvar.obalka);
                      context.go('/mapa');
                    },
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Ukázat na mapě'),
                  ),
                const Spacer(),
                IconButton(
                  tooltip: 'Údaje uživatele honitby',
                  icon: const Icon(Icons.badge_outlined),
                  onPressed: () => upravUzivateleHonitby(context, ref, h),
                ),
                IconButton(
                  tooltip: 'Smazat honitbu',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _smaz(context, ref),
                ),
              ],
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
    final v = [for (final c in pole.values) c.text.trim().isEmpty ? null : c.text.trim()];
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
