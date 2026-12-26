import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/nli/nli_klient.dart';
import '../../data/providers.dart';
import '../../theme/motiv_controller.dart';
import '../../widgets/spolecne.dart';
import '../mapa/mapa_stav.dart';
import '../mapa/styl_server.dart';
import '../../core/geo.dart';

/// Stažení mapy pro použití bez signálu.
///
/// Stahuje se aktuální výřez z obrazovky Mapa ve zvoleném podkladu,
/// v přiblížení 8 až 15.
class OfflineMapyScreen extends ConsumerStatefulWidget {
  const OfflineMapyScreen({super.key});

  @override
  ConsumerState<OfflineMapyScreen> createState() => _OfflineMapyScreenState();
}

class _OfflineMapyScreenState extends ConsumerState<OfflineMapyScreen> {
  /// Delší strana výřezu, nad kterou stahování nedovolíme (balík by byl
  /// zbytečně velký a trval by dlouho). Rastrové dlaždice jsou mnohem větší.
  static double _maxKm(Podklad p) => p.rastrovy ? 15 : 40;

  List<OfflineRegion> _oblasti = const [];
  double? _prubeh;
  String? _chyba;

  @override
  void initState() {
    super.initState();
    _nactiOblasti();
  }

  Future<void> _nactiOblasti() async {
    try {
      final oblasti = await getListOfRegions();
      if (mounted) setState(() => _oblasti = oblasti);
    } on Exception catch (e) {
      if (mounted) setState(() => _chyba = 'Seznam stažených map se nepodařilo načíst: $e');
    }
  }

  Podklad? _podklad;
  bool _stahujiHranice = false;

  static LatLngBounds _hranice(Vyrez v) =>
      LatLngBounds(southwest: LatLng(v.jih, v.zapad), northeast: LatLng(v.sever, v.vychod));

  /// Stáhne jeden styl mapy a počká, až je celý v telefonu.
  ///
  /// `downloadOfflineRegion` se vrací hned po založení oblasti, konec stahování
  /// hlásí až událost [Success] nebo [Error]. Nedokončenou oblast smaže, aby
  /// v telefonu nezabírala místo.
  static Future<void> _stahniStyl(
    OfflineRegionDefinition oblast,
    Map<String, dynamic> metadata,
    ValueChanged<double> prubeh,
  ) async {
    final hotovo = Completer<void>();
    // Chyba může přijít dřív, než na ni níž začneme čekat.
    hotovo.future.ignore();
    final zalozena = await downloadOfflineRegion(
      oblast,
      metadata: metadata,
      onEvent: (udalost) {
        if (hotovo.isCompleted) return;
        switch (udalost) {
          case InProgress():
            prubeh(
              udalost.requiredResourceCount > 0
                  ? udalost.completedResourceCount / udalost.requiredResourceCount
                  : (udalost.progress / 100).clamp(0.0, 1.0),
            );
          case Success():
            hotovo.complete();
          case Error():
            hotovo.completeError(udalost.cause);
        }
      },
    );
    try {
      await hotovo.future;
    } on PlatformException {
      try {
        await deleteOfflineRegion(zalozena.id);
      } on PlatformException {
        // Některé chyby oblast smažou samy.
      }
      rethrow;
    }
  }

  Future<void> _stahni(Vyrez vyrez, Podklad podklad, String nazev) async {
    // Stahování doběhne, i když uživatel obrazovku opustí. Pak už `ref` nejde
    // použít, proto si služby vezmeme předem.
    final nli = ref.read(nliKlientProvider);
    final mezipamet = ref.read(nliMezipametProvider);
    // Stejný název a podklad znamená aktualizaci: starou mapu smažeme, až bude
    // nová celá stažená.
    final stare = _oblasti.where((o) => o.metadata['nazev'] == nazev && o.metadata['podklad'] == podklad.name).toList();
    setState(() {
      _prubeh = 0;
      _chyba = null;
    });
    await setOfflineTileCountLimit(100000);
    StylServer? server;
    try {
      // Základní mapa má tmavý a světlý styl, stáhnou se oba.
      final styly = podklad.stylyOffline;
      if (styly.any((s) => s.startsWith('assets/'))) server = await StylServer.spust();
      for (var i = 0; i < styly.length; i++) {
        await _stahniStyl(
          OfflineRegionDefinition(
            bounds: _hranice(vyrez),
            mapStyleUrl: styly[i].startsWith('assets/') ? server!.adresa(styly[i]) : styly[i],
            minZoom: 8,
            maxZoom: podklad.maxZoomOffline,
          ),
          {'nazev': nazev, 'podklad': podklad.name, 'styl': styly[i], 'stazeno': DateTime.now().toIso8601String()},
          (podil) {
            if (mounted) setState(() => _prubeh = (i + podil) / styly.length);
          },
        );
      }
      for (final o in stare) {
        try {
          await deleteOfflineRegion(o.id);
        } on PlatformException {
          // Stejný výřez nahradí MapLibre sám, starou oblast pak už nenajdeme.
        }
      }
      // Hranice honiteb NLI pro tuto oblast, aby byly vidět i bez signálu.
      if (mounted) setState(() => _stahujiHranice = true);
      try {
        final obrysy = await nli.obrysyProOffline(vyrez);
        await mezipamet.uloz(_klic(nazev, podklad.name), vyrez, obrysy);
      } on Exception {
        if (mounted) setState(() => _chyba = 'Mapa je stažená, ale hranice honiteb NLI se stáhnout nepodařilo.');
      }
    } on PlatformException catch (e) {
      if (mounted) setState(() => _chyba = 'Stažení se nepovedlo: ${e.message ?? e.code}');
    } on Exception catch (e) {
      if (mounted) setState(() => _chyba = 'Stažení se nepovedlo: $e');
    } finally {
      await server?.zavri();
    }
    if (mounted) {
      setState(() {
        _prubeh = null;
        _stahujiHranice = false;
      });
    }
    await _nactiOblasti();
  }

  static String _klic(String nazev, String? podklad) => '$nazev|$podklad';

  Future<void> _smaz(OfflineRegion o) async {
    await deleteOfflineRegion(o.id);
    final nazev = o.metadata['nazev']?.toString();
    if (nazev != null) await ref.read(nliMezipametProvider).smaz(_klic(nazev, o.metadata['podklad']?.toString()));
    await _nactiOblasti();
  }

  /// Navrhne „Moje honitba“, a když už taková mapa je, „Moje honitba 2“ atd.
  String _volnyNazev(Podklad podklad) {
    final pouzite = {
      for (final o in _oblasti)
        if (o.metadata['podklad'] == podklad.name) o.metadata['nazev'],
    };
    const zaklad = 'Moje honitba';
    if (!pouzite.contains(zaklad)) return zaklad;
    var cislo = 2;
    while (pouzite.contains('$zaklad $cislo')) {
      cislo++;
    }
    return '$zaklad $cislo';
  }

  Future<void> _zeptejNazevAStahni(Vyrez vyrez, Podklad podklad) async {
    final ovladac = TextEditingController(text: _volnyNazev(podklad));
    final nazev = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Název oblasti'),
        content: TextField(
          controller: ovladac,
          autofocus: true,
          decoration: const InputDecoration(helperText: 'Stejný název nahradí dříve staženou mapu', helperMaxLines: 2),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Zrušit')),
          TextButton(onPressed: () => Navigator.pop(c, ovladac.text.trim()), child: const Text('Stáhnout')),
        ],
      ),
    );
    ovladac.dispose();
    if (nazev != null && nazev.isNotEmpty) await _stahni(vyrez, podklad, nazev);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(motivProvider);
    final vyrez = ref.watch(vyrezMapyProvider);
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final podklad = _podklad ?? ref.watch(nastaveniMapyProvider).podklad;
    final km = vyrez == null ? null : (vyrez.sirkaKm > vyrez.vyskaKm ? vyrez.sirkaKm : vyrez.vyskaKm);
    final prilisVelky = km != null && km > _maxKm(podklad);

    // Základní mapa je stažená dvakrát (tmavý a světlý styl), ukážeme ji jednou.
    final podleNazvu = <(String, Podklad), List<OfflineRegion>>{};
    for (final o in _oblasti) {
      final p = Podklad.values.where((p) => p.name == o.metadata['podklad']).firstOrNull ?? Podklad.zakladni;
      podleNazvu.putIfAbsent((o.metadata['nazev']?.toString() ?? 'Oblast ${o.id}', p), () => []).add(o);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Offline mapy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Karta(
            nadpis: 'Stáhnout výřez z mapy',
            ikona: Icons.download_for_offline_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vyrez == null
                      ? 'Nejdřív otevřete Mapu a nastavte výřez, který chcete mít bez signálu.'
                      : prilisVelky
                      ? 'Výřez je široký ${km.round()} km. Na mapě si přibližte oblast honitby (pro tento podklad nejvýš ${_maxKm(podklad).round()} km).'
                      : 'Stáhne se to, co je teď vidět na obrazovce Mapa (${km!.toStringAsFixed(1)} km). '
                            'Hodí se to udělat doma přes Wi-Fi.',
                  style: text.bodyLarge,
                ),
                const SizedBox(height: 16),
                Text('Podklad', style: text.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in Podklad.values)
                      ChoiceChip(
                        label: Text(p.nazev),
                        selected: p == podklad,
                        showCheckmark: false,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: _prubeh != null ? null : (_) => setState(() => _podklad = p),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_prubeh != null) ...[
                  LinearProgressIndicator(value: _stahujiHranice ? null : _prubeh, minHeight: 8),
                  const SizedBox(height: 8),
                  Text(_stahujiHranice ? 'Stahuji hranice honiteb NLI…' : 'Stahuji… ${(_prubeh! * 100).round()} %'),
                ] else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: vyrez == null || prilisVelky ? null : () => _zeptejNazevAStahni(vyrez, podklad),
                      icon: const Icon(Icons.download),
                      label: const Text('Stáhnout tuto oblast'),
                    ),
                  ),
                if (_chyba != null) ...[
                  const SizedBox(height: 12),
                  Text(_chyba!, style: TextStyle(color: barvy.error)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Stažené oblasti', style: text.titleMedium),
          const SizedBox(height: 8),
          if (podleNazvu.isEmpty) Text('Zatím žádné.', style: TextStyle(color: barvy.onSurfaceVariant, fontSize: 16)),
          for (final MapEntry(key: (nazev, p), value: oblasti) in podleNazvu.entries)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const Icon(Icons.map_outlined),
              title: Text(nazev),
              subtitle: Text('${p.nazev} mapa, přiblížení 8–${p.maxZoomOffline.round()}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Smazat oblast',
                onPressed: () async {
                  for (final o in oblasti) {
                    await _smaz(o);
                  }
                },
              ),
            ),
          const SizedBox(height: 20),
          Text(
            'S mapou se stáhnou i hranice honiteb NLI pro stejnou oblast. Katastrální mapa je jen online.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
