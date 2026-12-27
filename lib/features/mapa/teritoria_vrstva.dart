/// Teritoria zvěře na mapě: data pro vykreslení, volba ve Vrstvách mapy
/// a panel při kreslení obvodu.
library;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo.dart';
import '../../data/barvy_honiteb.dart' show hexBarvy;
import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../data/teritoria.dart';
import '../../data/typy.dart';
import '../../theme/motivy.dart';
import '../../widgets/spolecne.dart';
import 'mapa_stav.dart';
import 'teritorium_sheet.dart';

Map<String, dynamic> _prvek(Map<String, dynamic> geometrie, [Map<String, dynamic> vlastnosti = const {}]) => {
  'type': 'Feature',
  'properties': vlastnosti,
  'geometry': geometrie,
};

Map<String, dynamic> _bod(Souradnice s) => {
  'type': 'Point',
  'coordinates': [s.lon, s.lat],
};

/// Zapnutá teritoria, jejich popisky a místa úlovků v jednom zdroji pro mapu.
/// Popisek je zvláštní bod: u plochy by ho MapLibre opakoval v každé dlaždici.
Map<String, dynamic> teritoriaGeojson(List<Teritorium> teritoria, List<Ulovek> ulovky, NastaveniMapy n) => {
  'type': 'FeatureCollection',
  'features': [
    for (final t in teritoria)
      if (n.ukazujeDruh(t.druh)) ...[
        _prvek(t.tvar.geojsonGeometrie, {'barva': hexBarvy(barvaDruhu(t.druh))}),
        if (t.tvar.bodUvnitr case final stred?)
          _prvek(_bod(stred), {
            'barva': hexBarvy(barvaDruhu(t.druh)),
            'popisek': t.obdobi == ObdobiTeritoria.celorocne
                ? kratkyDruh(t.druh)
                : '${kratkyDruh(t.druh)}\n${t.obdobi.nazev.toLowerCase()}',
          }),
      ],
    for (final u in ulovkySPolohou(ulovky))
      if (n.ukazujeDruh(u.druh))
        _prvek(_bod((lat: u.lat!, lon: u.lon!)), {'barva': hexBarvy(barvaDruhu(u.druh)), 'ulovek': true}),
  ],
};

/// Rozkreslený obvod: body, čára a od tří bodů i plocha.
Map<String, dynamic> kresleniGeojson(Kresleni? k) {
  final body = k?.body ?? const <Souradnice>[];
  return {
    'type': 'FeatureCollection',
    'features': [
      if (body.length == 2)
        _prvek({
          'type': 'LineString',
          'coordinates': [
            for (final b in body) [b.lon, b.lat],
          ],
        }),
      if (body.length > 2) _prvek(Polygon([body]).geojsonGeometrie),
      for (final b in body) _prvek(_bod(b)),
    ],
  };
}

/// Část listu Vrstvy mapy: zapnutí teritorií, filtr druhů a nové teritorium.
class VolbaTeritorii extends ConsumerWidget {
  const VolbaTeritorii({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nastaveniMapyProvider);
    final ovladac = ref.read(nastaveniMapyProvider.notifier);
    // Ve filtru jsou jen druhy, které na mapě opravdu něco mají.
    final naMape = {
      for (final t in ref.watch(teritoriaProvider).value ?? const <Teritorium>[]) t.druh,
      for (final u in ulovkySPolohou(ref.watch(ulovkyProvider).value ?? const [])) u.druh,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Teritoria spárkaté zvěře'),
          subtitle: const Text('Zakreslené oblasti podle druhu, tečky jsou úlovky'),
          value: n.teritoria,
          onChanged: (v) => ovladac.nastav(n.copyWith(teritoria: v)),
        ),
        if (n.teritoria && naMape.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final d in druhySparkate.where(naMape.contains))
                FilterChip(
                  avatar: ZnackaDruhu(d),
                  label: Text(kratkyDruh(d)),
                  selected: !n.skryteDruhy.contains(d),
                  onSelected: (v) => ovladac.nastav(
                    n.copyWith(skryteDruhy: v ? n.skryteDruhy.difference({d}) : {...n.skryteDruhy, d}),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  ref.read(kresleniProvider.notifier).zacni();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.pentagon_outlined),
                label: const Text('Zakreslit teritorium'),
              ),
            ),
            const InfoTlacitko(
              nadpis: 'Teritoria spárkaté zvěře',
              texty: [
                'Teritoria zakreslujete sami podle pozorování, pobytových znaků a fotopastí. Úlovky s uloženou '
                    'polohou se přidají samy jako tečky v barvě druhu. Aplikace k úlovku předvyplní místo, kde ho '
                    'zapisujete, proto ho při zápisu z domova zkontrolujte.',
                'Veřejná mapa teritorií v podrobnosti honitby není. Úřední statistiky jsou jen za větší územní celky.',
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Barevný čtvereček druhu, stejná barva jako na mapě.
class ZnackaDruhu extends StatelessWidget {
  const ZnackaDruhu(this.druh, {super.key, this.velikost = 16});

  final String druh;
  final double velikost;

  @override
  Widget build(BuildContext context) => Container(
    width: velikost,
    height: velikost,
    decoration: BoxDecoration(color: barvaDruhu(druh), borderRadius: Zaobleni.drobny),
  );
}

/// Ovládání při kreslení obvodu. Body se přidávají klepnutím do mapy.
class PanelKresleni extends ConsumerWidget {
  const PanelKresleni({super.key});

  static const vyska = 128.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final body = ref.watch(kresleniProvider)?.body ?? const <Souradnice>[];
    final ovladac = ref.read(kresleniProvider.notifier);
    final barvy = Theme.of(context).colorScheme;
    final krizi = obvodSeKrizi(body);
    final hotovo = body.length > 2 && !krizi;
    final pokyn = krizi
        ? 'Obvod se kříží, vraťte poslední bod'
        : body.length < 3
        ? 'Klepáním do mapy obejděte okraj teritoria'
        : '${Polygon([body]).plochaHa.round()} ha';

    return SizedBox(
      height: vyska,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 12),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        pokyn,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: krizi ? barvy.error : barvy.onSurface),
                      ),
                    ),
                    IconButton(tooltip: 'Zrušit kreslení', icon: const Icon(Icons.close), onPressed: ovladac.konec),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: body.isEmpty ? null : ovladac.zpet,
                        icon: const Icon(Icons.undo),
                        label: const Text('Zpět'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: hotovo ? () => _dokonci(context, ref) : null,
                        icon: const Icon(Icons.check),
                        label: const Text('Hotovo'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Nové teritorium se zeptá na druh. U překreslení se jen vymění obvod.
  Future<void> _dokonci(BuildContext context, WidgetRef ref) async {
    final k = ref.read(kresleniProvider);
    if (k == null) return;
    final obvod = Polygon([k.body]).toGeojson();
    final ovladac = ref.read(kresleniProvider.notifier);
    if (k.teritoriumId case final id?) {
      await ref.read(databazeProvider).ulozTeritorium(TeritoriaTabulkaCompanion(polygonGeojson: Value(obvod)), id: id);
      ovladac.konec();
    } else if (await ukazFormularTeritoria(context, obvod: obvod)) {
      ovladac.konec();
    }
  }
}
