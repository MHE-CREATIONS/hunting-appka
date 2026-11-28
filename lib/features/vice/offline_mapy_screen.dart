import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/motiv_controller.dart';
import '../../widgets/spolecne.dart';
import '../mapa/mapa_stav.dart';
import '../mapa/mapove_zdroje.dart';

/// Stažení základní mapy pro použití bez signálu.
///
/// Stahuje se aktuální výřez z obrazovky Mapa, v přiblížení 8 až 15,
/// pro tmavý i světlý styl.
class OfflineMapyScreen extends ConsumerStatefulWidget {
  const OfflineMapyScreen({super.key});

  @override
  ConsumerState<OfflineMapyScreen> createState() => _OfflineMapyScreenState();
}

class _OfflineMapyScreenState extends ConsumerState<OfflineMapyScreen> {
  /// Delší strana výřezu, nad kterou stahování nedovolíme (balík by byl
  /// zbytečně velký a trval by dlouho).
  static const _maxKm = 40.0;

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

  static double _sirkaKm(LatLngBounds b) {
    const kmNaStupen = 111.32;
    final vyska = (b.northeast.latitude - b.southwest.latitude) * kmNaStupen;
    final stredLat = (b.northeast.latitude + b.southwest.latitude) / 2;
    final sirka = (b.northeast.longitude - b.southwest.longitude) * kmNaStupen * math.cos(stredLat * math.pi / 180);
    return math.max(vyska.abs(), sirka.abs());
  }

  Future<void> _stahni(LatLngBounds vyrez, String nazev) async {
    setState(() {
      _prubeh = 0;
      _chyba = null;
    });
    await setOfflineTileCountLimit(100000);
    try {
      // Stáhneme oba styly, aby offline fungoval tmavý i denní režim.
      final styly = [MapoveZdroje.stylTmavy, MapoveZdroje.stylSvetly];
      for (var i = 0; i < styly.length; i++) {
        await downloadOfflineRegion(
          OfflineRegionDefinition(bounds: vyrez, mapStyleUrl: styly[i], minZoom: 8, maxZoom: 15),
          metadata: {'nazev': nazev, 'styl': styly[i], 'stazeno': DateTime.now().toIso8601String()},
          onEvent: (udalost) {
            if (!mounted) return;
            if (udalost is InProgress) {
              final podil = udalost.requiredResourceCount > 0
                  ? udalost.completedResourceCount / udalost.requiredResourceCount
                  : (udalost.progress / 100).clamp(0.0, 1.0);
              setState(() => _prubeh = (i + podil) / styly.length);
            } else if (udalost is Error) {
              setState(() => _chyba = 'Stažení se nepovedlo: ${udalost.cause.message ?? udalost.cause.code}');
            }
          },
        );
      }
    } on Exception catch (e) {
      if (mounted) setState(() => _chyba = 'Stažení se nepovedlo: $e');
    }
    if (mounted) setState(() => _prubeh = null);
    await _nactiOblasti();
  }

  Future<void> _smaz(OfflineRegion o) async {
    await deleteOfflineRegion(o.id);
    await _nactiOblasti();
  }

  Future<void> _zeptejNazevAStahni(LatLngBounds vyrez) async {
    final ovladac = TextEditingController(text: 'Moje honitba');
    final nazev = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Název oblasti'),
        content: TextField(controller: ovladac, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Zrušit')),
          TextButton(onPressed: () => Navigator.pop(c, ovladac.text.trim()), child: const Text('Stáhnout')),
        ],
      ),
    );
    ovladac.dispose();
    if (nazev != null && nazev.isNotEmpty) await _stahni(vyrez, nazev);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(motivProvider);
    final vyrez = ref.watch(vyrezMapyProvider);
    final text = Theme.of(context).textTheme;
    final barvy = Theme.of(context).colorScheme;
    final km = vyrez == null ? null : _sirkaKm(vyrez);
    final prilisVelky = km != null && km > _maxKm;

    // Každá oblast je stažená dvakrát (tmavý a světlý styl), ukážeme ji jednou.
    final podleNazvu = <String, List<OfflineRegion>>{};
    for (final o in _oblasti) {
      podleNazvu.putIfAbsent(o.metadata['nazev']?.toString() ?? 'Oblast ${o.id}', () => []).add(o);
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
                      ? 'Výřez je široký ${km.round()} km. Na mapě si přibližte oblast honitby (nejvýš $_maxKm km).'
                      : 'Stáhne se to, co je teď vidět na obrazovce Mapa (${km!.toStringAsFixed(1)} km), '
                            'pro tmavý i denní vzhled. Hodí se to udělat doma přes Wi-Fi.',
                  style: text.bodyLarge,
                ),
                const SizedBox(height: 16),
                if (_prubeh != null) ...[
                  LinearProgressIndicator(value: _prubeh, minHeight: 8),
                  const SizedBox(height: 8),
                  Text('Stahuji… ${(_prubeh! * 100).round()} %'),
                ] else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: vyrez == null || prilisVelky ? null : () => _zeptejNazevAStahni(vyrez),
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
          for (final MapEntry(key: nazev, value: oblasti) in podleNazvu.entries)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const Icon(Icons.map_outlined),
              title: Text(nazev),
              subtitle: const Text('Základní mapa, přiblížení 8–15'),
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
          const Pripravujeme(
            'Ortofoto a hranice honiteb se zatím offline neukládají. Hranice vaší honitby se uloží do telefonu '
            'v modulu Honitby.',
          ),
        ],
      ),
    );
  }
}
