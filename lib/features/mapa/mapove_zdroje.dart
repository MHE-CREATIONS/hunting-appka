import 'dart:io' show Platform;

import '../../theme/motivy.dart';

/// Mapové podklady. Každý podklad je samostatný styl mapy, takže jde stáhnout
/// pro offline použití.
enum Podklad {
  turisticka('Turistická', 'Vrstevnice, lesní cesty a stezky'),
  topograficka('Topografická', 'Státní mapa ČÚZK, podrobná a aktuální'),
  zakladni('Základní', 'Jednoduchá mapa, tmavá v nočním režimu'),
  ortofoto('Ortofoto', 'Letecké snímky ČÚZK');

  const Podklad(this.nazev, this.popis);

  final String nazev;
  final String popis;

  /// Styl pro zobrazení v aplikaci (adresa nebo cesta k assetu).
  String styl(Motiv motiv) => switch (this) {
    turisticka => 'assets/mapy/turisticka.json',
    topograficka => 'assets/mapy/ztm.json',
    ortofoto => 'assets/mapy/ortofoto.json',
    zakladni => motiv == Motiv.denni ? MapoveZdroje.stylSvetly : MapoveZdroje.stylTmavy,
  };

  /// Styly ke stažení pro offline použití (adresy, kterým rozumí MapLibre).
  List<String> get stylyOffline => switch (this) {
    turisticka => [MapoveZdroje.assetUrl('assets/mapy/turisticka.json')],
    topograficka => [MapoveZdroje.assetUrl('assets/mapy/ztm.json')],
    ortofoto => [MapoveZdroje.assetUrl('assets/mapy/ortofoto.json')],
    zakladni => [MapoveZdroje.stylTmavy, MapoveZdroje.stylSvetly],
  };

  /// Nejvyšší stažené přiblížení. Mapa se dál umí přiblížit, jen zvětšuje.
  double get maxZoomOffline => 15;

  bool get rastrovy => this != zakladni;
}

abstract final class MapoveZdroje {
  /// Vektorová mapa OpenStreetMap od OpenFreeMap (licence ODbL).
  static const stylSvetly = 'https://tiles.openfreemap.org/styles/liberty';
  static const stylTmavy = 'https://tiles.openfreemap.org/styles/dark';

  /// Adresa stylu přibaleného v aplikaci, jak ji čte MapLibre na Androidu.
  static String assetUrl(String cesta) => Platform.isAndroid ? 'asset://flutter_assets/$cesta' : 'asset://$cesta';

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
