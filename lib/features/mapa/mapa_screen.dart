import 'dart:async';
import 'dart:math' show Point;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/poloha.dart';
import '../../data/databaze.dart';
import '../../data/providers.dart';
import '../../theme/motiv_controller.dart';
import '../../theme/motivy.dart';
import 'detail_zarizeni_sheet.dart';
import 'mapa_stav.dart';
import 'mapove_zdroje.dart';
import 'novy_bod_sheet.dart';
import 'vrstvy_sheet.dart';

/// Hlavní obrazovka. Aplikace se otevírá rovnou na mapě.
class MapaScreen extends ConsumerStatefulWidget {
  const MapaScreen({super.key});

  @override
  ConsumerState<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends ConsumerState<MapaScreen> {
  static const _zdrojOrtofoto = 'ortofoto';
  static const _zdrojHranice = 'nli-hranice';
  static const _zdrojZarizeni = 'zarizeni';
  static const _vrstvaOrtofoto = 'ortofoto-vrstva';
  static const _vrstvaHranice = 'nli-hranice-vrstva';
  static const _vrstvaBody = 'zarizeni-body';
  static const _vrstvaPopisky = 'zarizeni-popisky';

  MapLibreMapController? _mapa;
  bool _stylNacten = false;
  bool _sledujiPolohu = false;

  @override
  void initState() {
    super.initState();
    // O polohu požádáme hned při startu, mapa je hlavní obrazovka.
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(stavPolohyProvider.notifier).pozadej());
  }

  @override
  Widget build(BuildContext context) {
    final motiv = ref.watch(motivProvider);
    final poloha = ref.watch(stavPolohyProvider);
    final barvy = Theme.of(context).colorScheme;

    ref.listen(zarizeniProvider, (_, dalsi) => _obnovZarizeni(dalsi.value));
    ref.listen(nastaveniMapyProvider, (_, _) => _pouzijNastaveni());

    return Scaffold(
      body: Stack(
        children: [
          MapLibreMap(
            key: ValueKey(motiv == Motiv.denni),
            styleString: MapoveZdroje.stylPro(motiv),
            initialCameraPosition: const CameraPosition(target: LatLng(49.80, 15.47), zoom: 6.6),
            myLocationEnabled: poloha == StavPolohy.povoleno,
            myLocationTrackingMode: _sledujiPolohu ? MyLocationTrackingMode.tracking : MyLocationTrackingMode.none,
            myLocationRenderMode: MyLocationRenderMode.compass,
            compassEnabled: true,
            compassViewPosition: CompassViewPosition.topLeft,
            compassViewMargins: const Point(16, 120),
            attributionButtonPosition: AttributionButtonPosition.bottomLeft,
            logoEnabled: false,
            trackCameraPosition: true,
            onMapCreated: (c) => _mapa = c,
            onStyleLoadedCallback: _poNacteniStylu,
            onMapLongClick: (_, souradnice) => _novyBod(souradnice),
            onMapClick: _klepnuti,
            onCameraIdle: _ulozVyrez,
            onCameraTrackingDismissed: () => setState(() => _sledujiPolohu = false),
          ),
          // Noční režim: červený tlumicí filtr přes celou mapu.
          if (motiv == Motiv.nocni)
            const IgnorePointer(
              child: ColoredBox(color: Color(0xA6300000), child: SizedBox.expand()),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.topRight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _MapoveTlacitko(
                      ikona: Icons.layers_outlined,
                      popis: 'Vrstvy mapy',
                      onPressed: () => ukazVrstvy(context),
                    ),
                    const SizedBox(height: 12),
                    _MapoveTlacitko(
                      ikona: motiv == Motiv.nocni ? Icons.dark_mode : Icons.dark_mode_outlined,
                      popis: motiv == Motiv.nocni ? 'Vypnout noční režim' : 'Zapnout noční červený režim',
                      aktivni: motiv == Motiv.nocni,
                      onPressed: () => ref.read(motivProvider.notifier).prepniNocni(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 16,
            child: _MapoveTlacitko(
              ikona: _sledujiPolohu ? Icons.my_location : Icons.location_searching,
              popis: 'Moje poloha',
              aktivni: _sledujiPolohu,
              onPressed: _mojePoloha,
            ),
          ),
          Positioned(
            left: 12,
            right: 84,
            bottom: 24,
            child: IgnorePointer(
              child: Text(
                'Dlouhým stiskem přidáte místo',
                style: TextStyle(
                  color: barvy.onSurface,
                  fontSize: 13,
                  shadows: [Shadow(color: barvy.surface, blurRadius: 6)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _poNacteniStylu() async {
    final mapa = _mapa;
    if (mapa == null) return;
    final motiv = ref.read(motivProvider);

    await mapa.addSource(
      _zdrojOrtofoto,
      const RasterSourceProperties(
        tiles: [MapoveZdroje.ortofotoDlazdice],
        tileSize: 256,
        maxzoom: 20,
        attribution: MapoveZdroje.ortofotoAtribuce,
      ),
    );
    await mapa.addRasterLayer(
      _zdrojOrtofoto,
      _vrstvaOrtofoto,
      // Ve tmě ztlumené ortofoto, ať neoslňuje.
      RasterLayerProperties(rasterBrightnessMax: motiv == Motiv.denni ? 1.0 : 0.55),
    );

    await mapa.addSource(
      _zdrojHranice,
      const RasterSourceProperties(
        tiles: [MapoveZdroje.nliDlazdice],
        tileSize: 512,
        attribution: MapoveZdroje.nliAtribuce,
      ),
    );
    await mapa.addRasterLayer(
      _zdrojHranice,
      _vrstvaHranice,
      const RasterLayerProperties(rasterOpacity: 0.9),
      minzoom: 9,
    );

    await mapa.addGeoJsonSource(_zdrojZarizeni, _geojson(ref.read(zarizeniProvider).value ?? const []));
    final tmava = motiv != Motiv.denni;
    await mapa.addCircleLayer(
      _zdrojZarizeni,
      _vrstvaBody,
      CircleLayerProperties(
        circleRadius: 9,
        circleColor: ['get', 'barva'],
        circleStrokeWidth: 2.5,
        circleStrokeColor: tmava ? '#121F17' : '#FAF5EE',
      ),
    );
    await mapa.addSymbolLayer(
      _zdrojZarizeni,
      _vrstvaPopisky,
      SymbolLayerProperties(
        textField: ['get', 'nazev'],
        textFont: ['Noto Sans Regular'],
        textSize: 13,
        textOffset: [0, 1.3],
        textAnchor: 'top',
        textColor: tmava ? '#FAF5EE' : '#20392A',
        textHaloColor: tmava ? '#121F17' : '#FAF5EE',
        textHaloWidth: 1.5,
      ),
      minzoom: 12,
    );

    _stylNacten = true;
    await _pouzijNastaveni();
  }

  Future<void> _pouzijNastaveni() async {
    final mapa = _mapa;
    if (mapa == null || !_stylNacten) return;
    final n = ref.read(nastaveniMapyProvider);
    await mapa.setLayerVisibility(_vrstvaOrtofoto, n.podklad == Podklad.ortofoto);
    await mapa.setLayerVisibility(_vrstvaHranice, n.hraniceHoniteb);
    await mapa.setLayerVisibility(_vrstvaBody, n.zarizeni);
    await mapa.setLayerVisibility(_vrstvaPopisky, n.zarizeni);
  }

  Future<void> _obnovZarizeni(List<Zarizeni>? seznam) async {
    if (seznam == null || !_stylNacten) return;
    await _mapa?.setGeoJsonSource(_zdrojZarizeni, _geojson(seznam));
  }

  Map<String, dynamic> _geojson(List<Zarizeni> seznam) => {
    'type': 'FeatureCollection',
    'features': [
      for (final z in seznam)
        {
          'type': 'Feature',
          'id': z.id,
          'properties': {'id': z.id, 'nazev': z.nazev, 'barva': _hex(z.typ.barva)},
          'geometry': {
            'type': 'Point',
            'coordinates': [z.lon, z.lat],
          },
        },
    ],
  };

  static String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  Future<void> _novyBod(LatLng souradnice) async {
    HapticFeedback.mediumImpact();
    await ukazNovyBod(context, lat: souradnice.latitude, lon: souradnice.longitude);
  }

  Future<void> _klepnuti(Point<double> bod, LatLng _) async {
    final mapa = _mapa;
    if (mapa == null || !_stylNacten) return;
    final nalezene = await mapa.queryRenderedFeatures(bod, [_vrstvaBody], null);
    if (nalezene.isEmpty || !mounted) return;
    final vlastnosti = (nalezene.first as Map)['properties'] as Map?;
    final id = (vlastnosti?['id'] as num?)?.toInt();
    final z = ref.read(zarizeniProvider).value?.where((z) => z.id == id).firstOrNull;
    if (z != null) await ukazDetailZarizeni(context, z);
  }

  Future<void> _ulozVyrez() async {
    final vyrez = await _mapa?.getVisibleRegion();
    if (vyrez != null) ref.read(vyrezMapyProvider.notifier).nastav(vyrez);
  }

  Future<void> _mojePoloha() async {
    final ok = await ref.read(stavPolohyProvider.notifier).pozadej();
    if (!mounted) return;
    if (!ok) {
      final stav = ref.read(stavPolohyProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            stav == StavPolohy.vypnuto
                ? 'Poloha je v telefonu vypnutá. Zapněte ji v rychlém nastavení.'
                : 'Aplikace nemá povolený přístup k poloze. Povolte ho v nastavení telefonu.',
          ),
        ),
      );
      return;
    }
    setState(() => _sledujiPolohu = true);
    final p = await ref.refresh(posledniPolohaProvider.future);
    if (p != null) {
      await _mapa?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(p.lat, p.lon), 15));
    }
  }
}

class _MapoveTlacitko extends StatelessWidget {
  const _MapoveTlacitko({required this.ikona, required this.popis, required this.onPressed, this.aktivni = false});

  final IconData ikona;
  final String popis;
  final VoidCallback onPressed;
  final bool aktivni;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    return Tooltip(
      message: popis,
      child: Material(
        color: aktivni ? barvy.primary : barvy.surfaceContainer,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: minDotyk,
            child: Icon(ikona, size: 28, color: aktivni ? barvy.onPrimary : barvy.onSurface, semanticLabel: popis),
          ),
        ),
      ),
    );
  }
}
