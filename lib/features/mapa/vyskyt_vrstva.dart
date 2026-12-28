/// Orientační výskyt zvěře: data pro mapu, volba druhu ve Vrstvách mapy
/// a přehled druhů u honitby.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formaty.dart';
import '../../core/geo.dart';
import '../../data/barvy_honiteb.dart' show hexBarvy;
import '../../data/providers.dart';
import '../../data/teritoria.dart';
import '../../data/vyskyt.dart';
import '../../widgets/spolecne.dart';
import 'mapa_stav.dart';
import 'teritoria_vrstva.dart' show ZnackaDruhu;

const _vysvetleni = [
  'Oblasti vznikly z nálezů, které lidé od roku 2010 zapsali do veřejných databází (GBIF). Kolem každého nálezu je '
      'okruh 5 km a blízké nálezy jsou spojené.',
  'Stejný okruh mají i honitby, kterým úřad stanovil normované stavy daného druhu. Rozhodnutí jsou z příloh '
      'nájemních smluv Lesů ČR z roku 2023 v registru smluv, některá jsou už z roku 2002. Pokrývají asi 120 honiteb.',
  'Na Mělnicku je přidaný i lov daňků a muflonů v honitbách v roce 2022. Čísla zveřejnil OMS Mělník, nejspíš '
      'zahrnují jen samce.',
  'Prázdné místo neznamená, že tu druh není, jen ho tu nikdo nezapsal. Platí to hlavně pro jelena evropského. Než se '
      'pro honitbu rozhodnete, ověřte si výskyt u uživatele honitby.',
  'Vaše teritoria a úlovky v honitbě mají před odhadem přednost.',
  'Lov v kraji je počet ulovených kusů za rok: ČSÚ, 1. 4. 2024 až 31. 3. 2025, přepočteno na 1 000 ha rozlohy kraje. Siku, kamzíka a jelence tabulka '
      'po krajích neuvádí.',
];

/// Oblast a nálezy druhu [druh] pro mapu. Null = nic nekreslit.
Map<String, dynamic> vyskytGeojson(Vyskyt? vyskyt, String? druh) {
  final v = vyskyt?.druhy[druh];
  final vlastnosti = {'barva': hexBarvy(barvaDruhu(druh ?? ''))};
  return {
    'type': 'FeatureCollection',
    'features': [
      if (v != null) ...[
        {
          'type': 'Feature',
          'properties': {...vlastnosti, 'oblast': true},
          'geometry': _multiPolygon(v.oblast),
        },
        {
          'type': 'Feature',
          'properties': vlastnosti,
          'geometry': {
            'type': 'MultiPoint',
            'coordinates': [
              for (final n in v.nalezy) [n.lon, n.lat],
            ],
          },
        },
      ],
    ],
  };
}

/// Prstence oblasti leží vedle sebe nebo v sobě (díry). GeoJSON chce díru
/// u jejího vnějšího obvodu, proto se podle něj roztřídí.
Map<String, dynamic> _multiPolygon(Polygon oblast) {
  final vnejsi = <List<List<Souradnice>>>[];
  final diry = <List<Souradnice>>[];
  for (final r in oblast.prstence) {
    final uvnitrJineho = oblast.prstence.any((j) => !identical(j, r) && Polygon([j]).obsahuje(r.first));
    uvnitrJineho ? diry.add(r) : vnejsi.add([r]);
  }
  for (final d in diry) {
    vnejsi.firstWhere((v) => Polygon([v.first]).obsahuje(d.first)).add(d);
  }
  return {
    'type': 'MultiPolygon',
    'coordinates': [for (final v in vnejsi) Polygon(v).geojsonGeometrie['coordinates']],
  };
}

/// Část listu Vrstvy mapy: který druh se má na mapě ukázat.
class VolbaVyskytu extends ConsumerWidget {
  const VolbaVyskytu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nastaveniMapyProvider);
    final druhy = ref.watch(vyskytProvider).value?.druhy ?? const {};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Expanded(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Orientační výskyt druhu'),
                subtitle: Text('Z veřejných nálezů a údajů o honitbách'),
              ),
            ),
            InfoTlacitko(nadpis: 'Orientační výskyt', texty: _vysvetleni),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final d in druhySparkate.where(druhy.containsKey))
              ChoiceChip(
                avatar: ZnackaDruhu(d),
                label: Text(kratkyDruh(d)),
                selected: n.vyskytDruhu == d,
                showCheckmark: false,
                onSelected: (v) =>
                    ref.read(nastaveniMapyProvider.notifier).nastav(n.copyWith(vyskytDruhu: () => v ? d : null)),
              ),
          ],
        ),
      ],
    );
  }
}

/// Štítek na mapě: který druh vrstva ukazuje, křížkem se vypne.
class StitekVyskytu extends ConsumerWidget {
  const StitekVyskytu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nastaveniMapyProvider);
    final druh = n.vyskytDruhu;
    if (druh == null) return const SizedBox.shrink();
    return InputChip(
      avatar: ZnackaDruhu(druh),
      label: Text('Výskyt: ${kratkyDruh(druh)}'),
      deleteButtonTooltipMessage: 'Vypnout výskyt',
      onDeleted: () => ref.read(nastaveniMapyProvider.notifier).nastav(n.copyWith(vyskytDruhu: () => null)),
    );
  }
}

/// Zvěř v okolí honitby, i té, kterou uživatel nezná. Klepnutí na druh ho
/// ukáže na mapě. [tvar] může být i jediný bod, když hranice není k dispozici.
class ZverVOkoliSekce extends ConsumerWidget {
  const ZverVOkoliSekce({super.key, required this.tvar, this.honitbaId, this.kod});

  final Polygon tvar;

  /// Uložená honitba, ke které patří úlovky. Null = honitba uložená není.
  final int? honitbaId;

  /// Úřední kód honitby, podle něj se dohledá zveřejněný lov.
  final String? kod;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vyskyt = ref.watch(vyskytProvider).value;
    final druhy = vyskyt?.vOkoli(tvar) ?? const [];
    if (druhy.isEmpty) return const SizedBox.shrink();
    final vlastni = vlastniDruhy(
      tvar,
      ref.watch(teritoriaProvider).value ?? const [],
      ref.watch(ulovkyProvider).value ?? const [],
      honitbaId: honitbaId,
    );
    final lov = vyskyt?.honitby[kod] ?? const {};
    final normovane = vyskyt?.normovane[kod] ?? const [];
    final barvy = Theme.of(context).colorScheme;
    final daleko = [
      for (final d in druhy)
        if (!vlastni.contains(d.druh) && d.stav == StavVyskytu.nedolozeny) d,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const NadpisSekce(
          'Zvěř v okolí, orientačně',
          akce: InfoTlacitko(nadpis: 'Zvěř v okolí', texty: _vysvetleni),
        ),
        SkupinaKarta(
          children: [
            ListTile(
              dense: true,
              title: Text(druhyPoCeleCr.map(kratkyDruh).join(' a ')),
              subtitle: const Text('Běžně po celé ČR'),
            ),
            for (final d in druhy)
              if (vlastni.contains(d.druh) || d.stav != StavVyskytu.nedolozeny)
                ListTile(
                  dense: true,
                  leading: ZnackaDruhu(d.druh, velikost: 20),
                  title: Text(kratkyDruh(d.druh)),
                  subtitle: !normovane.contains(d.druh) && lov[d.druh] == null && d.lovNa1000Ha == null
                      ? null
                      : Text(
                          [
                            if (normovane.contains(d.druh)) 'Normovaná zvěř honitby',
                            if (lov[d.druh] case final l?) 'Uloveno v honitbě ${l.kusy} (${l.rok})',
                            if (d.lovNa1000Ha case final kusy?) 'Lov v kraji ${_kusy(kusy)}',
                          ].join('\n'),
                        ),
                  trailing: vlastni.contains(d.druh)
                      ? const Stitek('Vlastní záznam', ikona: Icons.check)
                      : d.stav == StavVyskytu.dolozeny
                      ? const Stitek('Doložený', ikona: Icons.check)
                      : Stitek(
                          '${_km(d.kmKOblasti)} od hranice',
                          ikona: Icons.warning_amber_outlined,
                          barva: barvy.primary,
                        ),
                  onTap: () => _ukazNaMape(context, ref, d.druh),
                ),
            if (daleko.isNotEmpty)
              ListTile(
                dense: true,
                title: const Text('V okolí nedoložení'),
                subtitle: Text(
                  [
                    for (final d in daleko)
                      '${kratkyDruh(d.druh)} ${_km(d.kmKOblasti)}'
                          '${d.lovNa1000Ha == null ? '' : ', lov v kraji ${_kusy(d.lovNa1000Ha!)}'}',
                  ].join('\n'),
                ),
              ),
          ],
        ),
      ],
    );
  }

  static String _km(double km) => km < 1 ? 'do 1 km' : '${km.round()} km';

  // Pevné mezery, ať se číslo nerozdělí na dva řádky.
  static String _kusy(double na1000Ha) => '${formatCislo((na1000Ha * 10).round() / 10)}\u00a0/\u00a01\u00a0000\u00a0ha';

  void _ukazNaMape(BuildContext context, WidgetRef ref, String druh) {
    final n = ref.read(nastaveniMapyProvider);
    ref.read(nastaveniMapyProvider.notifier).nastav(n.copyWith(vyskytDruhu: () => druh));
    // Oddálit tak, aby byla vidět honitba i okraj výskytu kolem ní.
    final stred = tvar.bodUvnitr ?? tvar.prstence.first.first;
    ref.read(cilMapyProvider.notifier).ukaz(Vyrez.kolem(stred, km: 15));
    Navigator.of(context).pop();
  }
}
