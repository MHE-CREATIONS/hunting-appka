import '../../theme/motivy.dart';

/// Mapové podklady a vrstvy. Všechny jsou bez licenčních poplatků.
abstract final class MapoveZdroje {
  /// Vektorová mapa OpenStreetMap od OpenFreeMap (licence ODbL).
  /// Tuto mapu lze stáhnout pro offline použití.
  static const stylSvetly = 'https://tiles.openfreemap.org/styles/liberty';
  static const stylTmavy = 'https://tiles.openfreemap.org/styles/dark';

  static String stylPro(Motiv motiv) => motiv == Motiv.denni ? stylSvetly : stylTmavy;

  /// Ortofoto ČÚZK (otevřená data). Zatím jen online.
  static const ortofotoDlazdice =
      'https://ags.cuzk.gov.cz/arcgis1/rest/services/ORTOFOTO_WM/MapServer/tile/{z}/{y}/{x}';
  static const ortofotoAtribuce = 'Ortofoto © ČÚZK';

  /// Hranice honiteb, webová mapová služba NLI (Národní lesnický institut).
  /// Zakreslení není právně závazné a NLI neručí za úplnost.
  static const nliWms = 'https://geoportal.nli.gov.cz/wms_mysl/WMService.aspx';
  static const nliVrstvaHranic = 'Honitby_hranice';
  static const nliAtribuce = 'Hranice honiteb © NLI';

  static const nliDlazdice =
      '$nliWms?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=$nliVrstvaHranic'
      '&STYLES=&CRS=EPSG:3857&BBOX={bbox-epsg-3857}&WIDTH=512&HEIGHT=512'
      '&FORMAT=image/png&TRANSPARENT=true';
}
