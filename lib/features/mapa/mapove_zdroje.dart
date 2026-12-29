import 'dart:io' show Platform;

import 'package:flutter/services.dart' show AssetBundle;

import '../../theme/motivy.dart';

/// Mapové podklady. Každý podklad je samostatný styl mapy, takže jde stáhnout
/// pro offline použití.
enum Podklad {
  turisticka('Turistická', 'Lesní cesty, značené trasy, vrstevnice a posedy'),
  topograficka('Topografická', 'Státní mapa ČÚZK, podrobná a aktuální'),
  zakladni('Základní', 'Jednoduchá mapa, tmavá v nočním režimu'),
  ortofoto('Ortofoto', 'Letecké snímky ČÚZK');

  const Podklad(this.nazev, this.popis);

  final String nazev;
  final String popis;

  /// Styl pro zobrazení v aplikaci (adresa nebo cesta k assetu).
  String styl(Motiv motiv) => switch (this) {
    turisticka => motiv == Motiv.denni ? 'assets/mapy/turisticka_denni.json' : 'assets/mapy/turisticka_tmava.json',
    topograficka => 'assets/mapy/ztm.json',
    ortofoto => 'assets/mapy/ortofoto.json',
    zakladni => motiv == Motiv.denni ? MapoveZdroje.stylSvetly : MapoveZdroje.stylTmavy,
  };

  /// Styly ke stažení pro offline použití: adresa https, nebo cesta v assets
  /// (tu při stahování zpřístupní `StylServer`).
  List<String> get stylyOffline => switch (this) {
    // Turistická kreslí mimo přibalené honitby stejné dlaždice OpenFreeMap jako
    // základní mapa, stačí proto stáhnout světlý styl základní mapy.
    turisticka => [MapoveZdroje.stylSvetly],
    topograficka => ['assets/mapy/ztm.json'],
    ortofoto => ['assets/mapy/ortofoto.json'],
    zakladni => [MapoveZdroje.stylTmavy, MapoveZdroje.stylSvetly],
  };

  /// Nejvyšší stažené přiblížení. Mapa se dál umí přiblížit, jen zvětšuje.
  double get maxZoomOffline => 15;

  /// Krátké uvedení autorů přímo na mapě, vyžadují ho licence dat.
  String get autori => switch (this) {
    turisticka => '© OpenStreetMap, OpenMapTiles, ČÚZK',
    zakladni => '© OpenStreetMap, OpenMapTiles',
    topograficka || ortofoto => '© ČÚZK',
  };

  /// Úplné uvedení zdroje, ukáže se po klepnutí na [autori].
  String get zdroj => switch (this) {
    turisticka =>
      'Turistická mapa HuntXP: © přispěvatelé OpenStreetMap (licence ODbL), © OpenMapTiles, dlaždice OpenFreeMap. '
          'Výškopis © ČÚZK (DMR 5G, CC BY 4.0).',
    zakladni => 'Mapa © přispěvatelé OpenStreetMap (licence ODbL), © OpenMapTiles, dlaždice OpenFreeMap.',
    topograficka => 'Základní topografická mapa © ČÚZK (CC BY 4.0).',
    ortofoto => 'Ortofoto © ČÚZK (CC BY 4.0).',
  };

  bool get rastrovy => this == topograficka || this == ortofoto;

  /// Styl odkazuje na soubory přibalené v aplikaci. Musí se proto před použitím
  /// doplnit jejich adresa, viz [MapoveZdroje.nactiVlastniStyl].
  bool get vlastniStyl => this == turisticka;

  /// Písmo popisků, které aplikace kreslí přes podklad. Turistická má písma
  /// přibalená (fungují bez signálu), ostatní je berou z OpenFreeMap.
  String get pismo => vlastniStyl ? 'NotoSans-Regular' : 'Noto Sans Regular';
}

abstract final class MapoveZdroje {
  /// Vektorová mapa OpenStreetMap od OpenFreeMap (licence ODbL).
  static const stylSvetly = 'https://tiles.openfreemap.org/styles/liberty';
  static const stylTmavy = 'https://tiles.openfreemap.org/styles/dark';

  /// Adresa stylu přibaleného v aplikaci, jak ji čte MapLibre na Androidu.
  static String assetUrl(String cesta) => Platform.isAndroid ? 'asset://flutter_assets/$cesta' : 'asset://$cesta';

  /// Načte přibalený styl a doplní do něj adresu složky assets v telefonu.
  static Future<String> nactiVlastniStyl(AssetBundle balicek, String cesta) async =>
      (await balicek.loadString(cesta)).replaceAll('{aktiva}', assetUrl('assets'));

  /// Hranice honiteb, webová mapová služba NLI (Národní lesnický institut).
  /// Zakreslení není právně závazné a NLI neručí za úplnost.
  /// Stejné služby používá mapový portál NLI „Honitby ČR“ (ga.nli.gov.cz/DsNli/Mysl).
  static const nliWms = 'https://gp.nli.gov.cz/wms_mysl/service.svc/get';

  /// Starší adresa téže služby se stejnými daty, použije se při výpadku nové.
  static const nliWmsZalozni = 'https://geoportal.nli.gov.cz/wms_mysl/WMService.aspx';
  static const nliVrstvaHranic = 'Honitby_hranice';

  /// Přesné tvary honiteb (vektorově) včetně držitele a uživatele.
  static const nliWfs = 'https://gp.nli.gov.cz/wfs_uhul/service.svc/get';
  static const nliTypHonitby = 'gmgml:mysl_honi';

  /// Vyhledávání honiteb podle názvu nebo kódu.
  static const nliServiceMap = 'https://gp.nli.gov.cz/ws.Map/ServiceMap.svc';

  /// Katastrální mapa ČÚZK (dlaždice od přiblížení 17).
  static const katastr = 'https://services.cuzk.gov.cz/wmts/local-km-wmts-google/rest/WMTS/default/KN/{z}/{y}/{x}';
}
