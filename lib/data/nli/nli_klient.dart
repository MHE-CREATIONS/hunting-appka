import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../core/geo.dart';
import '../../features/mapa/mapove_zdroje.dart';
import 'nli_svg.dart';

/// Honitba podle služby NLI v jednom bodě.
class InfoHonitby {
  const InfoHonitby({required this.kod, required this.nazev, this.vymeraHa});

  final String kod;
  final String nazev;
  final double? vymeraHa;
}

class ChybaNli implements Exception {
  const ChybaNli(this.zprava);
  final String zprava;
  @override
  String toString() => zprava;
}

/// Klient služby „Honitby České republiky“ Národního lesnického institutu.
class NliKlient {
  NliKlient({http.Client? klient}) : _http = klient ?? http.Client();

  final http.Client _http;
  static const _casovyLimit = Duration(seconds: 25);

  Uri _adresa(Map<String, String> parametry) => Uri.parse(MapoveZdroje.nliWms).replace(
    queryParameters: {
      'SERVICE': 'WMS',
      'VERSION': '1.3.0',
      'LAYERS': MapoveZdroje.nliVrstvaHranic,
      'STYLES': '',
      'CRS': 'EPSG:4326',
      ...parametry,
    },
  );

  // WMS 1.3.0 s EPSG:4326 má pořadí os: šířka, délka.
  static String _bbox(Vyrez v) => '${v.jih},${v.zapad},${v.sever},${v.vychod}';

  /// Honitby v bodě. První je ta, ve které bod leží (služba vrací i sousední,
  /// pokud je bod blízko hranice).
  Future<List<InfoHonitby>> honitbyVBode(Souradnice bod) async {
    final vyrez = Vyrez.kolem(bod, km: 0.05);
    final odpoved = await _http
        .get(
          _adresa({
            'REQUEST': 'GetFeatureInfo',
            'QUERY_LAYERS': MapoveZdroje.nliVrstvaHranic,
            'BBOX': _bbox(vyrez),
            'WIDTH': '101',
            'HEIGHT': '101',
            'I': '50',
            'J': '50',
            'INFO_FORMAT': 'application/geo+json',
            'FEATURE_COUNT': '5',
          }),
        )
        .timeout(_casovyLimit);
    if (odpoved.statusCode != 200) throw ChybaNli('Služba NLI odpověděla chybou ${odpoved.statusCode}.');
    return parsujInfo(utf8.decode(odpoved.bodyBytes));
  }

  static List<InfoHonitby> parsujInfo(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final f in (data['features'] as List? ?? const []))
        if ((f as Map)['properties'] case final Map p)
          InfoHonitby(
            kod: '${p['Označení'] ?? ''}'.trim(),
            nazev: '${p['Název'] ?? ''}'.replaceAll(RegExp(r'\s+'), ' ').trim(),
            vymeraHa: double.tryParse('${p['Výměra (ha)'] ?? ''}'.replaceAll(',', '.')),
          ),
    ].where((h) => h.kod.isNotEmpty).toList();
  }

  /// Obrysy honiteb ve výřezu (z vektorové mapy SVG).
  Future<List<Polygon>> obrysyVeVyrezu(Vyrez vyrez, {double metruNaPx = 12}) async {
    final sirkaPx = (vyrez.sirkaKm * 1000 / metruNaPx).round().clamp(200, 4000);
    final vyskaPx = (vyrez.vyskaKm * 1000 / metruNaPx).round().clamp(200, 4000);
    final odpoved = await _http
        .get(
          _adresa({
            'REQUEST': 'GetMap',
            'BBOX': _bbox(vyrez),
            'WIDTH': '$sirkaPx',
            'HEIGHT': '$vyskaPx',
            'FORMAT': 'image/svg+xml',
          }),
        )
        .timeout(const Duration(seconds: 60));
    if (odpoved.statusCode != 200) throw ChybaNli('Služba NLI odpověděla chybou ${odpoved.statusCode}.');
    final text = utf8.decode(odpoved.bodyBytes);
    if (!text.contains('<svg')) throw const ChybaNli('Služba NLI nevrátila mapu hranic.');
    return parsujSvgHonitby(text, vyrez, sirkaPx: sirkaPx, vyskaPx: vyskaPx);
  }

  /// Tvar honitby, ve které leží [bod]. Výřez se zvětšuje, dokud se celá
  /// honitba nevejde (služba ořezává tvary na okraji výřezu).
  Future<Polygon?> tvarHonitby(Souradnice bod, {double? vymeraHa}) async {
    // Odhad velikosti z výměry: čtverec o stejné ploše, s rezervou.
    var km = vymeraHa == null ? 6.0 : math.max(3.0, math.sqrt(vymeraHa / 100) * 1.6);
    for (var pokus = 0; pokus < 3; pokus++) {
      final vyrez = Vyrez.kolem(bod, km: km);
      final obrysy = await obrysyVeVyrezu(vyrez, metruNaPx: math.max(8, km * 2000 / 3000));
      final tvar = obrysy.where((p) => p.obsahuje(bod)).firstOrNull;
      if (tvar == null) return null;
      // Celá honitba je uvnitř, když se nedotýká okraje výřezu.
      final o = tvar.obalka;
      final okraj = (vyrez.sever - vyrez.jih) * 0.01;
      final dotykaSe =
          o.jih <= vyrez.jih + okraj ||
          o.sever >= vyrez.sever - okraj ||
          o.zapad <= vyrez.zapad + okraj ||
          o.vychod >= vyrez.vychod - okraj;
      if (!dotykaSe) return tvar;
      km *= 2;
    }
    throw const ChybaNli('Honitba je příliš velká na stažení tvaru.');
  }
}
