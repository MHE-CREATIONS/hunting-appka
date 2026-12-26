import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/typy.dart';
import '../../widgets/spolecne.dart';
import '../ulovky/ulovek_detail.dart' show nazevUlovku;
import '../ulovky/ulovek_formular.dart' show popisPlomby;

/// Evidence plomb: vydané, použité na kus, ztracené a vrácené.
class PlombyScreen extends ConsumerStatefulWidget {
  const PlombyScreen({super.key});

  @override
  ConsumerState<PlombyScreen> createState() => _PlombyScreenState();
}

class _PlombyScreenState extends ConsumerState<PlombyScreen> {
  int _rok = DateTime.now().year;

  Future<void> _pridat() async {
    final serie = TextEditingController();
    final od = TextEditingController();
    final doC = TextEditingController();
    final druh = TextEditingController();
    final rok = TextEditingController(text: '$_rok');
    final ok = await showModalBottomSheet<bool>(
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
                Text('Přidat plomby', style: Theme.of(c).textTheme.titleLarge),
                const SizedBox(height: 4),
                const Text('Řadu zadáte čísly od–do, jednu plombu jen polem Od.'),
                const SizedBox(height: 12),
                TextField(
                  controller: serie,
                  decoration: const InputDecoration(labelText: 'Série (nepovinné)'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: od,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Číslo od'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: doC,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Číslo do'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: rok,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Rok'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: druh,
                  decoration: const InputDecoration(labelText: 'Pro druh (nepovinné, např. srnčí)'),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Přidat')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if ((ok ?? false) && od.text.trim().isNotEmpty) {
      final pocet = await ref
          .read(databazeProvider)
          .pridejPlomby(
            serie: textNeboNull(serie),
            od: od.text.trim(),
            doCisla: textNeboNull(doC),
            rok: int.tryParse(rok.text) ?? _rok,
            druh: textNeboNull(druh),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(pocet == 0 ? 'Tyto plomby už v evidenci jsou' : 'Přidáno plomb: $pocet')),
        );
      }
    }
    for (final c in [serie, od, doC, druh, rok]) {
      c.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final nacteno = ref.watch(plombyProvider).hasValue;
    final vsechny = ref.watch(plombyProvider).value ?? const <Plomba>[];
    final kusPodlePlomby = {
      for (final u in ref.watch(ulovkyProvider).value ?? const <Ulovek>[])
        if (u.plombaId != null) u.plombaId!: u,
    };
    final roky = {...vsechny.map((p) => p.rok), DateTime.now().year}.toList()..sort((a, b) => b - a);
    final plomby = vsechny.where((p) => p.rok == _rok).toList();
    int pocet(StavPlomby s) => plomby.where((p) => p.stav == s).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plomby'),
        actions: const [
          InfoTlacitko(
            nadpis: 'Plomby',
            texty: [
              'Zúčtovatelné plomby vydává orgán státní správy myslivosti (§ 49 odst. 1 zákona o myslivosti). '
                  'Přehled poslouží při jejich vyúčtování.',
              'Plomba přiřazená úlovku se označí jako použitá automaticky.',
            ],
          ),
        ],
      ),
      body: ListView(
        padding: Mezery.obrazovkaSFab,
        children: [
          if (roky.length > 1) ...[
            Wrap(
              spacing: 8,
              children: [
                for (final r in roky)
                  ChoiceChip(label: Text('$r'), selected: r == _rok, onSelected: (_) => setState(() => _rok = r)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              for (final (popis, hodnota) in [
                ('Vydané', plomby.length),
                ('Volné', pocet(StavPlomby.volna)),
                ('Použité', pocet(StavPlomby.pouzita)),
                ('Ztracené', pocet(StavPlomby.ztracena)),
              ])
                Expanded(
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        children: [
                          Text('$hodnota', style: text.headlineSmall?.copyWith(color: barvy.primary)),
                          Text(popis, style: text.bodySmall?.copyWith(color: barvy.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          NadpisSekce('Plomby $_rok'),
          if (nacteno && plomby.isEmpty) const PrazdnyStav(ikona: Icons.label_outline, text: 'Zatím žádné plomby'),
          if (plomby.isNotEmpty)
            // Klíč podle roku: po přepnutí roku začne seznam zase od začátku.
            SeznamPoCastech(
              key: ValueKey(_rok),
              pocet: plomby.length,
              davka: 50,
              radek: (context, i) {
                final p = plomby[i];
                final kus = kusPodlePlomby[p.id];
                return ListTile(
                  leading: Icon(switch (p.stav) {
                    StavPlomby.volna => Icons.label_outline,
                    StavPlomby.pouzita => Icons.label,
                    StavPlomby.ztracena => Icons.label_off_outlined,
                    StavPlomby.vracena => Icons.undo,
                  }),
                  title: Text(popisPlomby(p)),
                  subtitle: Text(
                    [
                      p.stav.nazev,
                      if (p.druh != null) p.druh!,
                      if (kus != null) '${nazevUlovku(kus)}, ${formatDatum(kus.datum)}',
                    ].join(' · '),
                  ),
                  onTap: kus != null ? () => context.push('/denik/ulovek/${kus.id}') : null,
                  trailing: kus != null
                      ? null
                      : PopupMenuButton<String>(
                          tooltip: 'Změnit stav',
                          onSelected: (v) async {
                            final db = ref.read(databazeProvider);
                            if (v == 'smazat') {
                              await db.smazPlombu(p.id);
                            } else {
                              await db.nastavStavPlomby(p.id, StavPlomby.values.byName(v));
                            }
                          },
                          itemBuilder: (_) => [
                            for (final s in [StavPlomby.volna, StavPlomby.ztracena, StavPlomby.vracena])
                              if (s != p.stav) PopupMenuItem(value: s.name, child: Text('Označit: ${s.nazev}')),
                            const PopupMenuItem(value: 'smazat', child: Text('Smazat (překlep)')),
                          ],
                        ),
                );
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pridat,
        icon: const Icon(Icons.add),
        label: const Text('Přidat plomby'),
      ),
    );
  }
}
