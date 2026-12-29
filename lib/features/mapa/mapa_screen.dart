import 'dart:async';
import 'dart:convert';
import 'dart:math' show Point;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/geo.dart';
import '../../core/hranice.dart';
import '../../data/barvy_honiteb.dart';
import '../../core/poloha.dart';
import '../../data/databaze.dart';
import '../../data/nli/oprava_hranic.dart';
import '../../data/providers.dart';
import '../../data/teritoria.dart';
import '../../data/vyskyt.dart';
import '../../theme/motiv_controller.dart';
import '../../theme/motivy.dart';
import 'detail_zarizeni_sheet.dart';
import 'honitba_sheet.dart';
import 'mapa_stav.dart';
import 'mapove_zdroje.dart';
import 'novy_bod_sheet.dart';
import 'teritoria_vrstva.dart';
import 'teritorium_sheet.dart';
import 'vitr_vrstva.dart';
import 'vrstvy_sheet.dart';
import 'vyskyt_vrstva.dart';
import 'zdroje_mapy.dart';

/// Hlavní obrazovka. Aplikace se otevírá rovnou na mapě.
class MapaScreen extends ConsumerStatefulWidget {
  const MapaScreen({super.key});

  @override
  ConsumerState<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends ConsumerState<MapaScreen> {
  static const _zdrojNli = 'nli-obrysy';
  static const _zdrojKatastr = 'katastr';
  static const _vrstvaKatastr = 'katastr';
  static const _zdrojMojeHonitby = 'moje-honitby';
  static const _zdrojHraniceHoniteb = 'moje-honitby-hranice';
  static const _vrstvaSpolecnaPodklad = 'moje-honitby-spolecna-podklad';
  static const _vrstvaSpolecnaCarky = 'moje-honitby-spolecna-carky';
  static const _zdrojZarizeni = 'zarizeni';
  static const _vrstvaPodklad = 'podklad';
  static const _vrstvaNli = 'nli-obrysy-cara';
  static const _vrstvaMojeVypln = 'moje-honitby-vypln';
  static const _vrstvaMojeCara = 'moje-honitby-cara';
  static const _vrstvaBody = 'zarizeni-body';
  static const _vrstvaPopisky = 'zarizeni-popisky';
  static const _zdrojTeritoria = 'teritoria';
  static const _vrstvaTeritoriaVypln = 'teritoria-vypln';
  static const _vrstvaTeritoriaCara = 'teritoria-cara';
  static const _vrstvaTeritoriaUlovky = 'teritoria-ulovky';
  static const _vrstvaTeritoriaPopisky = 'teritoria-popisky';
  static const _zdrojVyskyt = 'vyskyt';
  static const _zdrojKresleni = 'kresleni';

  /// Hranice NLI se načítají od tohoto přiblížení (jinak by výřez byl obří).
  static const _minZoomNli = 11.0;

  MapLibreMapController? _mapa;
  bool _stylNacten = false;
  bool _sledujiPolohu = false;
  CameraPosition _kamera = const CameraPosition(target: LatLng(49.80, 15.47), zoom: 6.6);

  /// Výřez, pro který už máme obrysy NLI, a obrysy samotné (přežijí změnu stylu).
  Vyrez? _nliVyrez;
  List<Polygon> _nliObrysy = const [];

  /// Druh, jehož výskyt je právě ve zdroji mapy.
  String? _vyskytNaMape;

  /// Číslo posledního dotazu. Starší odpověď, která dorazí později, se zahodí.
  int _nliPozadavek = 0;

  @override
  void initState() {
    super.initState();
    // O polohu požádáme hned při startu, mapa je hlavní obrazovka.
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(stavPolohyProvider.notifier).pozadej());
  }

  @override
  Widget build(BuildContext context) {
    final motiv = ref.watch(motivProvider);
    final podklad = ref.watch(nastaveniMapyProvider.select((n) => n.podklad));
    final cestaStylu = podklad.styl(motiv);
    // Vlastní styl se nejdřív načte z aplikace (zlomek sekundy), do té doby je null.
    final styl = podklad.vlastniStyl ? ref.watch(vlastniStylProvider(cestaStylu)).value : cestaStylu;
    final poloha = ref.watch(stavPolohyProvider);
    final barvy = Theme.of(context).colorScheme;

    ref.listen(zarizeniProvider, (_, dalsi) => _obnovZarizeni(dalsi.value));
    ref.listen(honitbyProvider, (_, dalsi) => _obnovMojeHonitby(dalsi.value));
    ref.listen(nastaveniMapyProvider, (_, _) => _pouzijNastaveni());
    ref.listen(teritoriaProvider, (_, _) => _obnovTeritoria());
    ref.listen(ulovkyProvider, (_, _) => _obnovTeritoria());
    ref.listen(kresleniProvider, (_, _) => _obnovKresleni());
    final kresli = ref.watch(kresleniProvider.select((k) => k != null));
    final vitr = ref.watch(nastaveniMapyProvider.select((n) => n.vitr));
    ref.listen(cilMapyProvider, (_, cil) => _ukazCil(cil));

    return Scaffold(
      body: Stack(
        children: [
          if (styl != null)
            MapLibreMap(
              // Změna podkladu nebo světlý/tmavý styl = nová mapa se stejnou kamerou.
              key: ValueKey('${podklad.name}-${motiv == Motiv.denni}'),
              styleString: styl,
              initialCameraPosition: _kamera,
              myLocationEnabled: poloha == StavPolohy.povoleno,
              myLocationTrackingMode: _sledujiPolohu ? MyLocationTrackingMode.tracking : MyLocationTrackingMode.none,
              // Směr telefonu jde ukázat jen s povolenou polohou, jinak MapLibre spadne na kontrole.
              myLocationRenderMode: poloha == StavPolohy.povoleno
                  ? MyLocationRenderMode.compass
                  : MyLocationRenderMode.normal,
              compassEnabled: true,
              compassViewPosition: CompassViewPosition.topLeft,
              compassViewMargins: const Point(16, 120),
              // Autory mapy ukazuje vlastní popisek [ZdrojeMapy].
              attributionEnabled: false,
              logoEnabled: false,
              trackCameraPosition: true,
              // Čárky větru se kreslí nad mapou zpříma, na nakloněné by neseděly.
              tiltGesturesEnabled: !vitr,
              onMapCreated: (c) => setState(() {
                _mapa = c;
                _stylNacten = false;
              }),
              onStyleLoadedCallback: _poNacteniStylu,
              onMapLongClick: (_, souradnice) => _novyBod(souradnice),
              onMapClick: _klepnuti,
              onCameraIdle: _kameraStoji,
              onCameraTrackingDismissed: () => setState(() => _sledujiPolohu = false),
            ),
          // Noční režim: červený tlumicí filtr přes celou mapu.
          if (motiv == Motiv.nocni)
            const IgnorePointer(
              child: ColoredBox(color: Color(0xA6300000), child: SizedBox.expand()),
            ),
          if (vitr && _mapa != null) ...[
            Positioned.fill(
              child: AnimaceVetru(key: ObjectKey(_mapa), mapa: _mapa!),
            ),
            if (!kresli) const Positioned.fill(child: ZamerovacVetru()),
          ],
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
                    const SizedBox(height: 12),
                    _MapoveTlacitko(
                      ikona: Icons.air,
                      popis: vitr ? 'Vypnout vítr' : 'Ukázat místní vítr',
                      aktivni: vitr,
                      onPressed: _prepniVitr,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SafeArea(
            child: Padding(padding: EdgeInsets.all(12), child: StitekVyskytu()),
          ),
          if (kresli) const Positioned(left: 12, right: 12, bottom: 12, child: PanelKresleni()),
          if (vitr && !kresli) const Positioned(left: 12, right: 12, bottom: 12, child: PanelVetru()),
          Positioned(
            left: 0,
            right: 84,
            bottom: kresli
                ? PanelKresleni.vyska + 12
                : vitr
                ? PanelVetru.vyska + 12
                : 0,
            child: const Align(alignment: Alignment.bottomLeft, heightFactor: 1, child: ZdrojeMapy()),
          ),
          Positioned(
            right: 12,
            bottom: kresli
                ? PanelKresleni.vyska + 24
                : vitr
                ? PanelVetru.vyska + 24
                : 16,
            child: _MapoveTlacitko(
              ikona: _sledujiPolohu ? Icons.my_location : Icons.location_searching,
              popis: 'Moje poloha',
              aktivni: _sledujiPolohu,
              kulate: true,
              onPressed: _mojePoloha,
            ),
          ),
          if (!kresli &&
              !vitr &&
              (ref.watch(zarizeniProvider).value?.isEmpty ?? true) &&
              (ref.watch(honitbyProvider).value?.isEmpty ?? true))
            Positioned(
              left: 12,
              right: 84,
              bottom: ZdrojeMapy.vyska,
              child: IgnorePointer(
                child: Text(
                  'Klepnutím vyberete honitbu, dlouhým stiskem přidáte místo',
                  style: TextStyle(
                    color: barvy.onSurface,
                    fontSize: 13,
                    shadows: [
                      Shadow(color: barvy.surface, blurRadius: 6),
                      Shadow(color: barvy.surface, blurRadius: 2),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Doplní do mapy zdroje a vrstvy aplikace. MapLibre je při každé změně
  /// podkladu zahodí, proto se vkládají znovu. Pořadí vrstev = pořadí volání,
  /// poslední je nahoře: katastr, hranice NLI, teritoria zvěře, moje honitby,
  /// zařízení, rozkreslené teritorium.
  Future<void> _poNacteniStylu() async {
    final mapa = _mapa;
    if (mapa == null) return;
    final motiv = ref.read(motivProvider);
    final podklad = ref.read(nastaveniMapyProvider).podklad;
    final tmava = motiv != Motiv.denni;

    // Rastrový podklad je světlý. Ve tmě ho jen mírně ztlumíme, ať je čitelný a neoslňuje.
    if (podklad.rastrovy && tmava) {
      await mapa.setLayerProperties(
        _vrstvaPodklad,
        RasterLayerProperties(rasterBrightnessMax: podklad == Podklad.ortofoto ? 0.7 : 0.82),
      );
    }

    // Katastrální mapa ČÚZK nad podkladem (dlaždice jsou jen od přiblížení 17).
    await mapa.addSource(
      _zdrojKatastr,
      const RasterSourceProperties(
        tiles: [MapoveZdroje.katastr],
        tileSize: 256,
        minzoom: 17,
        maxzoom: 20,
        attribution: 'Katastrální mapa © ČÚZK',
      ),
    );
    await mapa.addRasterLayer(
      _zdrojKatastr,
      _vrstvaKatastr,
      RasterLayerProperties(rasterOpacity: tmava ? 0.75 : 0.9),
      minzoom: 16.5,
    );

    // Hranice honiteb podle NLI (vektorově, bez vodoznaku).
    await mapa.addGeoJsonSource(_zdrojNli, _obrysyGeojson(_nliObrysy));
    await mapa.addLineLayer(
      _zdrojNli,
      _vrstvaNli,
      LineLayerProperties(
        lineColor: podklad == Podklad.ortofoto ? '#FF5A4E' : '#C2185B',
        lineWidth: [
          'interpolate',
          ['linear'],
          ['zoom'],
          11,
          1.5,
          15,
          3,
        ],
        lineOpacity: 0.85,
        lineDasharray: [3, 1.5],
      ),
    );

    // Orientační výskyt jednoho druhu. Přerušovaný okraj ho odlišuje od
    // teritorií, která uživatel zakreslil sám.
    _vyskytNaMape = null;
    await mapa.addGeoJsonSource(_zdrojVyskyt, vyskytGeojson(null, null));
    await mapa.addFillLayer(
      _zdrojVyskyt,
      'vyskyt-vypln',
      const FillLayerProperties(fillColor: ['get', 'barva'], fillOpacity: 0.16),
      filter: const ['has', 'oblast'],
    );
    await mapa.addLineLayer(
      _zdrojVyskyt,
      'vyskyt-okraj',
      const LineLayerProperties(lineColor: ['get', 'barva'], lineWidth: 2, lineDasharray: [3, 2]),
      filter: const ['has', 'oblast'],
    );
    await mapa.addCircleLayer(
      _zdrojVyskyt,
      'vyskyt-nalezy',
      const CircleLayerProperties(circleRadius: 3, circleColor: ['get', 'barva'], circleOpacity: 0.8),
      filter: const [
        '!',
        ['has', 'oblast'],
      ],
    );

    // Teritoria zvěře pod hranicemi honiteb, ať hranice zůstanou čitelné.
    await mapa.addGeoJsonSource(_zdrojTeritoria, _teritoriaGeojson());
    await mapa.addFillLayer(
      _zdrojTeritoria,
      _vrstvaTeritoriaVypln,
      const FillLayerProperties(fillColor: ['get', 'barva'], fillOpacity: 0.28),
      filter: const [
        '==',
        ['geometry-type'],
        'Polygon',
      ],
    );
    await mapa.addLineLayer(
      _zdrojTeritoria,
      _vrstvaTeritoriaCara,
      const LineLayerProperties(lineColor: ['get', 'barva'], lineWidth: 2.5, lineJoin: 'round'),
      filter: const [
        '==',
        ['geometry-type'],
        'Polygon',
      ],
    );

    // Moje uložené honitby: hranice v barvě honitby, jemná výplň. Společná
    // hranice dvou honiteb je přerušovaná ve dvou barvách.
    final honitby = ref.read(honitbyProvider).value ?? const <Honitba>[];
    await mapa.addGeoJsonSource(_zdrojMojeHonitby, _honitbyGeojson(honitby));
    await mapa.addFillLayer(
      _zdrojMojeHonitby,
      _vrstvaMojeVypln,
      const FillLayerProperties(fillColor: ['get', 'barva'], fillOpacity: 0.08),
    );
    await mapa.addGeoJsonSource(_zdrojHraniceHoniteb, _hraniceGeojson ?? _prazdne);
    const sirka = [
      'interpolate',
      ['linear'],
      ['zoom'],
      8,
      2,
      15,
      4.5,
    ];
    await mapa.addLineLayer(
      _zdrojHraniceHoniteb,
      _vrstvaMojeCara,
      const LineLayerProperties(lineColor: ['get', 'barva'], lineWidth: sirka, lineOpacity: 0.95, lineJoin: 'round'),
      filter: [
        '!=',
        ['get', 'spolecna'],
        true,
      ],
    );
    await mapa.addLineLayer(
      _zdrojHraniceHoniteb,
      _vrstvaSpolecnaPodklad,
      const LineLayerProperties(lineColor: ['get', 'barva2'], lineWidth: sirka, lineOpacity: 0.95),
      filter: [
        '==',
        ['get', 'spolecna'],
        true,
      ],
    );
    await mapa.addLineLayer(
      _zdrojHraniceHoniteb,
      _vrstvaSpolecnaCarky,
      const LineLayerProperties(
        lineColor: ['get', 'barva'],
        lineWidth: sirka,
        lineOpacity: 0.95,
        lineDasharray: [2, 2],
      ),
      filter: [
        '==',
        ['get', 'spolecna'],
        true,
      ],
    );
    unawaited(_spocitejHranice(honitby));

    await mapa.addCircleLayer(
      _zdrojTeritoria,
      _vrstvaTeritoriaUlovky,
      CircleLayerProperties(
        circleRadius: 4.5,
        circleColor: ['get', 'barva'],
        circleStrokeWidth: 1.5,
        circleStrokeColor: tmava ? '#FAF5EE' : '#20392A',
      ),
      filter: const ['has', 'ulovek'],
    );
    await mapa.addGeoJsonSource(_zdrojZarizeni, _geojson(ref.read(zarizeniProvider).value ?? const []));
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
        textFont: [podklad.pismo],
        textSize: 13,
        textOffset: [0, 1.3],
        textAnchor: 'top',
        textColor: tmava ? '#FAF5EE' : '#20392A',
        textHaloColor: tmava ? '#121F17' : '#FAF5EE',
        textHaloWidth: 1.5,
      ),
      minzoom: 12,
    );

    await mapa.addSymbolLayer(
      _zdrojTeritoria,
      _vrstvaTeritoriaPopisky,
      SymbolLayerProperties(
        textField: ['get', 'popisek'],
        textFont: [podklad.pismo],
        textSize: 14,
        textColor: tmava ? '#FAF5EE' : '#20392A',
        textHaloColor: tmava ? '#121F17' : '#FAF5EE',
        textHaloWidth: 1.5,
      ),
      filter: const ['has', 'popisek'],
      minzoom: 11,
    );

    // Právě kreslený obvod úplně nahoře.
    await mapa.addGeoJsonSource(_zdrojKresleni, kresleniGeojson(ref.read(kresleniProvider)));
    await mapa.addFillLayer(
      _zdrojKresleni,
      'kresleni-vypln',
      const FillLayerProperties(fillColor: '#FFFFFF', fillOpacity: 0.25),
      filter: const [
        '==',
        ['geometry-type'],
        'Polygon',
      ],
    );
    // Tmavý okraj pod bílou čarou, ať je obvod vidět na světlé mapě i ortofotu.
    for (final (nazev, barva, sirkaCary) in [('kresleni-okraj', '#121F17', 6.0), ('kresleni-cara', '#FFFFFF', 3.0)]) {
      await mapa.addLineLayer(
        _zdrojKresleni,
        nazev,
        LineLayerProperties(lineColor: barva, lineWidth: sirkaCary, lineJoin: 'round', lineCap: 'round'),
        filter: const [
          '!=',
          ['geometry-type'],
          'Point',
        ],
      );
    }
    await mapa.addCircleLayer(
      _zdrojKresleni,
      'kresleni-body',
      const CircleLayerProperties(
        circleRadius: 7,
        circleColor: '#FFFFFF',
        circleStrokeWidth: 2.5,
        circleStrokeColor: '#121F17',
      ),
      filter: const [
        '==',
        ['geometry-type'],
        'Point',
      ],
    );

    _stylNacten = true;
    await _pouzijNastaveni();
    final cil = ref.read(cilMapyProvider);
    if (cil != null) await _ukazCil(cil);
  }

  /// Zapne a vypne vrstvy podle nastavení (list Vrstvy mapy).
  Future<void> _pouzijNastaveni() async {
    final mapa = _mapa;
    if (mapa == null || !_stylNacten) return;
    final n = ref.read(nastaveniMapyProvider);
    await mapa.setLayerVisibility(_vrstvaNli, n.hraniceHoniteb);
    await mapa.setLayerVisibility(_vrstvaKatastr, n.katastr);
    await mapa.setLayerVisibility(_vrstvaBody, n.zarizeni);
    await mapa.setLayerVisibility(_vrstvaPopisky, n.zarizeni);
    await _obnovTeritoria();
    await _obnovVyskyt();
    if (n.hraniceHoniteb) await _nactiObrysyNli();
  }

  /// Posune mapu na výřez, o který požádala jiná obrazovka ([cilMapyProvider]).
  Future<void> _ukazCil(Vyrez? cil) async {
    final mapa = _mapa;
    if (cil == null || mapa == null || !_stylNacten) return;
    ref.read(cilMapyProvider.notifier).hotovo();
    await mapa.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(southwest: LatLng(cil.jih, cil.zapad), northeast: LatLng(cil.sever, cil.vychod)),
        left: 40,
        top: 80,
        right: 40,
        bottom: 80,
      ),
    );
  }

  Future<void> _kameraStoji() async {
    final mapa = _mapa;
    if (mapa == null) return;
    _kamera = mapa.cameraPosition ?? _kamera;
    final b = await mapa.getVisibleRegion();
    ref.read(vyrezMapyProvider.notifier).nastav(_naVyrez(b));
    if (ref.read(nastaveniMapyProvider).hraniceHoniteb) await _nactiObrysyNli();
  }

  static Vyrez _naVyrez(LatLngBounds b) => Vyrez(
    jih: b.southwest.latitude,
    zapad: b.southwest.longitude,
    sever: b.northeast.latitude,
    vychod: b.northeast.longitude,
  );

  /// Stáhne obrysy honiteb NLI pro viditelný výřez (s rezervou kolem), pokud
  /// je mapa dost přiblížená a výřez ještě nemáme.
  Future<void> _nactiObrysyNli() async {
    final mapa = _mapa;
    if (mapa == null || !_stylNacten || (mapa.cameraPosition?.zoom ?? 0) < _minZoomNli) return;
    final viditelny = _naVyrez(await mapa.getVisibleRegion());
    final nacteny = _nliVyrez;
    if (nacteny != null && nacteny.obsahuje(viditelny)) return;
    final vyrez = viditelny.rozsir(0.5);
    final pozadavek = ++_nliPozadavek;
    // Se slabým signálem čeká dotaz na NLI i minutu, proto nejdřív ukážeme
    // hranice uložené s offline mapou (když tu nějaké jsou).
    final ulozene = await ref.read(nliMezipametProvider).obrysy(vyrez);
    if (pozadavek != _nliPozadavek || !mounted) return;
    if (ulozene.isNotEmpty) await _ukazObrysyNli(ulozene);
    try {
      final obrysy = await ref.read(nliKlientProvider).obrysyVeVyrezu(vyrez);
      if (pozadavek != _nliPozadavek || !mounted) return;
      _nliVyrez = vyrez;
      await _ukazObrysyNli(obrysy);
      // NLI odpovídá, takže je čas opravit hranice ze starších verzí.
      unawaited(opravHranice(ref.read(databazeProvider), ref.read(nliKlientProvider), ref.read(nliMezipametProvider)));
    } on Exception {
      // Bez signálu nebo výpadek NLI: zkusí se to znovu při dalším posunu mapy.
    }
  }

  Future<void> _ukazObrysyNli(List<Polygon> obrysy) async {
    _nliObrysy = obrysy;
    if (_stylNacten) await _mapa?.setGeoJsonSource(_zdrojNli, _obrysyGeojson(obrysy));
  }

  static Map<String, dynamic> _obrysyGeojson(List<Polygon> obrysy) => {
    'type': 'FeatureCollection',
    'features': [
      for (final p in obrysy) {'type': 'Feature', 'properties': <String, dynamic>{}, 'geometry': p.geojsonGeometrie},
    ],
  };

  static Map<String, dynamic> _honitbyGeojson(List<Honitba> honitby) => {
    'type': 'FeatureCollection',
    'features': [
      for (final h in honitby)
        if (h.hraniceGeojson != null)
          {
            'type': 'Feature',
            'properties': {'id': h.id, 'nazev': h.nazev, 'barva': hexBarvy(barvaHonitby(h, honitby))},
            'geometry': jsonDecode(h.hraniceGeojson!),
          },
    ],
  };

  static const _prazdne = <String, dynamic>{'type': 'FeatureCollection', 'features': <dynamic>[]};

  /// Poslední spočtené hranice (přežijí změnu stylu mapy).
  Map<String, dynamic>? _hraniceGeojson;
  int _hranicePozadavek = 0;

  Future<void> _obnovMojeHonitby(List<Honitba>? seznam) async {
    if (seznam == null || !_stylNacten) return;
    await _mapa?.setGeoJsonSource(_zdrojMojeHonitby, _honitbyGeojson(seznam));
    await _spocitejHranice(seznam);
  }

  /// Rozdělí hranice na vlastní a společné úseky (v samostatném vlákně,
  /// velké honitby mají tisíce bodů).
  Future<void> _spocitejHranice(List<Honitba> honitby) async {
    final pozadavek = ++_hranicePozadavek;
    final tvary = {for (final h in honitby) h.id: ?h.tvar};
    final barvy = {for (final h in honitby) h.id: hexBarvy(barvaHonitby(h, honitby))};
    final useky = tvary.length < 2 ? _bezSousedu(tvary) : await compute(rozdelHranice, tvary);
    if (pozadavek != _hranicePozadavek || !mounted) return;
    _hraniceGeojson = {
      'type': 'FeatureCollection',
      'features': [
        for (final u in useky)
          {
            'type': 'Feature',
            'properties': {
              'barva': barvy[u.honitbaA],
              'spolecna': u.spolecna,
              if (u.spolecna) 'barva2': barvy[u.honitbaB],
            },
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                for (final b in u.body) [b.lon, b.lat],
              ],
            },
          },
      ],
    };
    if (_stylNacten) await _mapa?.setGeoJsonSource(_zdrojHraniceHoniteb, _hraniceGeojson!);
  }

  static List<UsekHranice> _bezSousedu(Map<int, Polygon> tvary) => [
    for (final MapEntry(key: id, value: p) in tvary.entries)
      for (final r in p.prstence)
        if (r.isNotEmpty) UsekHranice(body: [...r, r.first], honitbaA: id),
  ];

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
          'properties': {'id': z.id, 'nazev': z.nazev, 'barva': hexBarvy(z.typ.barva)},
          'geometry': {
            'type': 'Point',
            'coordinates': [z.lon, z.lat],
          },
        },
    ],
  };

  Map<String, dynamic> _teritoriaGeojson() => teritoriaGeojson(
    ref.read(teritoriaProvider).value ?? const [],
    ref.read(ulovkyProvider).value ?? const [],
    ref.read(nastaveniMapyProvider),
  );

  Future<void> _obnovTeritoria() async {
    if (_stylNacten) await _mapa?.setGeoJsonSource(_zdrojTeritoria, _teritoriaGeojson());
  }

  /// Data výskytu se čtou z aplikace, až když je vrstva poprvé potřeba.
  Future<void> _obnovVyskyt() async {
    final chtene = ref.read(nastaveniMapyProvider).vyskytDruhu;
    if (chtene == _vyskytNaMape) return;
    final data = chtene == null ? null : await ref.read(vyskytProvider.future);
    if (!mounted || !_stylNacten || ref.read(nastaveniMapyProvider).vyskytDruhu != chtene) return;
    _vyskytNaMape = chtene;
    await _mapa?.setGeoJsonSource(_zdrojVyskyt, vyskytGeojson(data, chtene));
  }

  Future<void> _obnovKresleni() async {
    if (_stylNacten) await _mapa?.setGeoJsonSource(_zdrojKresleni, kresleniGeojson(ref.read(kresleniProvider)));
  }

  Future<void> _novyBod(LatLng souradnice) async {
    HapticFeedback.mediumImpact();
    if (ref.read(kresleniProvider) != null) {
      ref.read(kresleniProvider.notifier).pridej((lat: souradnice.latitude, lon: souradnice.longitude));
      return;
    }
    await ukazNovyBod(context, lat: souradnice.latitude, lon: souradnice.longitude);
  }

  /// Klepnutí: při kreslení přidá bod. Jinak nejdřív zařízení, pak teritoria
  /// zvěře, moje honitba a nakonec dotaz na NLI.
  Future<void> _klepnuti(Point<double> bod, LatLng souradnice) async {
    final mapa = _mapa;
    if (mapa == null || !_stylNacten) return;
    if (ref.read(kresleniProvider) != null) {
      ref.read(kresleniProvider.notifier).pridej((lat: souradnice.latitude, lon: souradnice.longitude));
      return;
    }
    final nalezene = await mapa.queryRenderedFeatures(bod, [_vrstvaBody], null);
    if (!mounted) return;
    if (nalezene.isNotEmpty) {
      final vlastnosti = (nalezene.first as Map)['properties'] as Map?;
      final id = (vlastnosti?['id'] as num?)?.toInt();
      final z = ref.read(zarizeniProvider).value?.where((z) => z.id == id).firstOrNull;
      if (z != null) await ukazDetailZarizeni(context, z);
      return;
    }
    final s = (lat: souradnice.latitude, lon: souradnice.longitude);
    final nastaveni = ref.read(nastaveniMapyProvider);
    final teritoria = ref.read(teritoriaProvider).value ?? const <Teritorium>[];
    if (teritoria.any((t) => nastaveni.ukazujeDruh(t.druh) && t.tvar.obsahuje(s))) {
      await ukazTeritoriaVMiste(context, s);
      return;
    }
    // Uvnitř uložené honitby ukážeme ji, jinak se zeptáme NLI.
    for (final h in ref.read(honitbyProvider).value ?? const <Honitba>[]) {
      if (h.tvar?.obsahuje(s) ?? false) {
        await ukazUlozenouHonitbu(context, h);
        return;
      }
    }
    if (ref.read(nastaveniMapyProvider).hraniceHoniteb && (mapa.cameraPosition?.zoom ?? 0) >= 9) {
      await ukazHonitbuVBode(context, s);
    }
  }

  Future<void> _prepniVitr() async {
    final n = ref.read(nastaveniMapyProvider);
    ref.read(nastaveniMapyProvider.notifier).nastav(n.copyWith(vitr: !n.vitr));
    if (!n.vitr && (_mapa?.cameraPosition?.tilt ?? 0) > 0) await _mapa?.animateCamera(CameraUpdate.tiltTo(0));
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
  const _MapoveTlacitko({
    required this.ikona,
    required this.popis,
    required this.onPressed,
    this.aktivni = false,
    this.kulate = false,
  });

  final IconData ikona;
  final String popis;
  final VoidCallback onPressed;
  final bool aktivni;

  /// Kulaté je jen tlačítko polohy, ostatní ovládání mapy je hranaté.
  final bool kulate;

  @override
  Widget build(BuildContext context) {
    final barvy = Theme.of(context).colorScheme;
    final ShapeBorder tvar = kulate ? const CircleBorder() : Zaobleni.tvarPrvku;
    return Tooltip(
      message: popis,
      child: Material(
        color: aktivni ? barvy.primary : barvy.surfaceContainer,
        shape: tvar,
        elevation: 3,
        child: InkWell(
          customBorder: tvar,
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
