/// Služby Národního lesnického institutu (NLI) s hranicemi honiteb.
///
/// NLI nemá jedno rozhraní, které by umělo všechno, proto se používají tři:
///  - WMS: rychlá mapa hranic pro výřez (jako obrázek SVG) a „co je v bodě“,
///  - WFS: přesný tvar a údaje jedné honitby, zato pomalé (kolem 10 s)
///    a často přetížené (odpovídá pak chybou 500 „queue full“),
///  - ServiceMap: vyhledávání, jediné vrací názvy se správnou diakritikou.
///
/// Adresy jsou v `mapove_zdroje.dart`. Jestli služby odpovídají, hlídá na
/// GitHubu workflow „Kontrola mapových zdrojů“.
library;

import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../core/geo.dart';
import '../../core/krovak.dart';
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
  NliKlient({http.Client? klient, this.pauzaMeziPokusy = const Duration(seconds: 1)}) : _http = klient ?? http.Client();

  final http.Client _http;

  /// Čekání před opakováním dotazu (testy ho zkracují na nulu).
  final Duration pauzaMeziPokusy;
  static const _casovyLimit = Duration(seconds: 25);

  /// Adresa se skládá ručně, protože `Uri(queryParameters:)` z prázdné hodnoty
  /// udělá jen `STYLES` bez rovnítka. NLI pak mapu odmítne s tím, že povinný
  /// parametr chybí.
  Uri _adresa(Map<String, String> parametry, {String sluzba = MapoveZdroje.nliWms}) {
    final vse = {
      'SERVICE': 'WMS',
      'VERSION': '1.3.0',
      'LAYERS': MapoveZdroje.nliVrstvaHranic,
      'STYLES': '',
      'CRS': 'EPSG:4326',
      ...parametry,
    };
    final dotaz = [for (final MapEntry(:key, :value) in vse.entries) '$key=${Uri.encodeQueryComponent(value)}'];
    return Uri.parse('$sluzba?${dotaz.join('&')}');
  }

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
  ///
  /// Při prohlížení mapy stačí jeden pokus, při dalším posunu se zeptá znovu.
  /// Pro ukládání se nastaví [vytrvale]: viz [_stahniSvg].
  Future<List<Polygon>> obrysyVeVyrezu(Vyrez vyrez, {double metruNaPx = 12, bool vytrvale = false}) async {
    final sirkaPx = (vyrez.sirkaKm * 1000 / metruNaPx).round().clamp(200, 4000);
    final vyskaPx = (vyrez.vyskaKm * 1000 / metruNaPx).round().clamp(200, 4000);
    final parametry = {
      'REQUEST': 'GetMap',
      'BBOX': _bbox(vyrez),
      'WIDTH': '$sirkaPx',
      'HEIGHT': '$vyskaPx',
      'FORMAT': 'image/svg+xml',
    };
    final svg = vytrvale
        ? await _stahniSvg(parametry)
        : await _stahniSvgJednou(_adresa(parametry), const Duration(seconds: 60));
    return _svgStranou(svg, vyrez, sirkaPx, vyskaPx);
  }

  /// Server NLI občas na minutu zamrzne a hned další dotaz už projde. Proto se
  /// zkouší třikrát a střídá se nová a stará adresa služby (stejná data).
  Future<String> _stahniSvg(Map<String, String> parametry) async {
    // Poslední pokus čeká déle, aby prošel i na slabém signálu.
    const pokusy = [
      (sluzba: MapoveZdroje.nliWms, limit: _casovyLimit),
      (sluzba: MapoveZdroje.nliWmsZalozni, limit: _casovyLimit),
      (sluzba: MapoveZdroje.nliWms, limit: Duration(seconds: 60)),
    ];
    for (var pokus = 0; ; pokus++) {
      try {
        return await _stahniSvgJednou(_adresa(parametry, sluzba: pokusy[pokus].sluzba), pokusy[pokus].limit);
      } on Exception {
        if (pokus == pokusy.length - 1) rethrow;
      }
      await Future<void>.delayed(pauzaMeziPokusy);
    }
  }

  Future<String> _stahniSvgJednou(Uri adresa, Duration limit) async {
    final odpoved = await _http.get(adresa).timeout(limit);
    if (odpoved.statusCode != 200) throw ChybaNli('Služba NLI odpověděla chybou ${odpoved.statusCode}.');
    final text = utf8.decode(odpoved.bodyBytes);
    // Chybu umí služba poslat i se stavem 200, jen jako XML místo obrázku.
    if (!text.contains('<svg')) {
      throw const ChybaNli('Server NLI hranici neposlal. Zkuste to za chvíli znovu.');
    }
    return text;
  }

  /// Rozbor velké mapy trvá desítky milisekund a běží při každém větším posunu
  /// mapy. V samostatném vlákně (isolate) kvůli němu mapa neškubne. Metoda je
  /// statická schválně: jinak by se do vlákna posílal i HTTP klient a to nejde.
  static Future<List<Polygon>> _svgStranou(String svg, Vyrez vyrez, int sirkaPx, int vyskaPx) =>
      Isolate.run(() => parsujSvgHonitby(svg, vyrez, sirkaPx: sirkaPx, vyskaPx: vyskaPx));

  /// Tvar honitby [kod] z mapy, když víme, v jakém obdélníku leží (řekne to
  /// vyhledávání). Mapa kódy neobsahuje, proto se u každého tvaru, který se
  /// do obdélníku vejde, zeptáme, která honitba tam je. Výsledkem jsou všechny
  /// části honitby, i ty od sebe vzdálené.
  Future<({Polygon tvar, double? vymeraHa})?> tvarVObdelniku(String kod, Vyrez obdelnik) async {
    final km = math.max(obdelnik.sirkaKm, obdelnik.vyskaKm);
    final obrysy = await obrysyVeVyrezu(obdelnik.rozsir(0.1), metruNaPx: math.max(8, km * 1000 / 3000), vytrvale: true);
    // Rezerva na zaokrouhlení mapy a převod souřadnic, asi 200 m.
    const rezerva = 0.002;
    final kandidati = [
      for (final p in obrysy)
        if (p.obalka case final o
            when o.jih > obdelnik.jih - rezerva &&
                o.sever < obdelnik.sever + rezerva &&
                o.zapad > obdelnik.zapad - rezerva &&
                o.vychod < obdelnik.vychod + rezerva)
          if (p.bodUvnitr case final Souradnice bod) (tvar: p, bod: bod, plocha: p.plochaHa),
    ]..sort((a, b) => b.plocha.compareTo(a.plocha));

    final casti = <Polygon>[];
    double? vymera;
    var plocha = 0.0;
    // Po čtyřech najednou: rychlejší, a server NLI to nezatíží.
    const najednou = 4, nejvic = 40;
    for (var i = 0; i < math.min(kandidati.length, nejvic); i += najednou) {
      final skupina = kandidati.skip(i).take(najednou).toList();
      final odpovedi = await Future.wait([for (final k in skupina) honitbyVBode(k.bod)]);
      for (final (j, info) in odpovedi.indexed) {
        final h = info.firstOrNull;
        if (h?.kod != kod) continue;
        casti.add(skupina[j].tvar);
        plocha += skupina[j].plocha;
        vymera ??= h!.vymeraHa;
      }
      if (vymera != null && plocha > vymera * 0.99) break;
    }
    if (casti.isEmpty) return null;
    return (tvar: Polygon([for (final c in casti) ...c.prstence]), vymeraHa: vymera);
  }

  /// Tvar honitby [kod], ve které leží [bod]. Záloha pro případ, že nejde ani
  /// vyhledávání a obdélník honitby neznáme. Výřez se zvětšuje, dokud se celá
  /// honitba nevejde (služba ořezává tvary na okraji výřezu).
  Future<Polygon?> tvarHonitby(Souradnice bod, {required String kod, double? vymeraHa}) async {
    // Odhad velikosti z výměry: čtverec o stejné ploše, s rezervou.
    var km = vymeraHa == null ? 6.0 : math.max(3.0, math.sqrt(vymeraHa / 100) * 1.6);
    // Na která místa jsme se už ptali (ve větším výřezu jsou znovu) a co tam je.
    final zname = <Souradnice, bool>{};
    for (var pokus = 0; pokus < 3; pokus++) {
      final vyrez = Vyrez.kolem(bod, km: km);
      final obrysy = await obrysyVeVyrezu(vyrez, metruNaPx: math.max(8, km * 2000 / 3000), vytrvale: true);
      final cast = obrysy.where((p) => p.obsahuje(bod)).firstOrNull;
      if (cast == null) return null;
      final tvar = await _pridejDalsiCasti(cast, obrysy, kod: kod, vymeraHa: vymeraHa, zname: zname);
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

  /// Honitbu rozdělenou třeba silnicí kreslí mapa jako několik samostatných
  /// tvarů a nijak neoznačí, že patří k sobě. Dokud plocha nesedí s výměrou,
  /// zeptáme se proto na kód u okolních tvarů, od nejbližšího.
  Future<Polygon> _pridejDalsiCasti(
    Polygon cast,
    List<Polygon> obrysy, {
    required String kod,
    required double? vymeraHa,
    required Map<Souradnice, bool> zname,
  }) async {
    const nejvicDotazu = 15;
    if (vymeraHa == null) return cast;
    var tvar = cast;
    final kandidati = [
      for (final p in obrysy)
        if (!identical(p, cast)) (tvar: p, vzdalenost: _mezera(cast.obalka, p.obalka)),
    ]..sort((a, b) => a.vzdalenost.compareTo(b.vzdalenost));

    var dotazu = 0;
    for (final k in kandidati) {
      final chybi = vymeraHa - tvar.plochaHa;
      // Výměra v evidenci a plocha tvaru se o pár procent liší i u celé honitby.
      if (chybi < vymeraHa * 0.03) break;
      if (k.tvar.plochaHa > chybi + vymeraHa * 0.1) continue;
      final uvnitr = k.tvar.bodUvnitr;
      if (uvnitr == null) continue;
      var patri = zname.entries.where((z) => k.tvar.obsahuje(z.key)).firstOrNull?.value;
      if (patri == null) {
        if (dotazu++ == nejvicDotazu) break;
        patri = (await honitbyVBode(uvnitr)).firstOrNull?.kod == kod;
        zname[uvnitr] = patri;
      }
      if (patri) tvar = Polygon([...tvar.prstence, ...k.tvar.prstence]);
    }
    return tvar;
  }

  /// Mezera mezi obdélníky ve stupních, 0 když se překrývají.
  static double _mezera(Vyrez a, Vyrez b) {
    final lat = math.max(0.0, math.max(a.jih - b.sever, b.jih - a.sever));
    final lon = math.max(0.0, math.max(a.zapad - b.vychod, b.zapad - a.vychod));
    return math.sqrt(lat * lat + lon * lon);
  }
}

/// Honitba nalezená vyhledáváním NLI (název má správnou diakritiku).
class NavrhHonitby {
  const NavrhHonitby({required this.kod, required this.nazev, this.obdelnik});

  final String kod;
  final String nazev;

  /// Obdélník, ve kterém celá honitba leží.
  final Vyrez? obdelnik;
}

/// Uživatel honitby podle evidence NLI (rozložená adresa).
class UzivatelHonitby {
  const UzivatelHonitby({required this.nazev, this.adresa, this.psc, this.ic});

  final String nazev;
  final String? adresa;
  final String? psc;
  final String? ic;

  /// NLI vrací uživatele jedním textem: „Myslivecký spolek X, 123, Obec, 66491 Obec“.
  static UzivatelHonitby? zTextu(String? text, {String? ic}) {
    final casti = (text ?? '')
        .split(',')
        .map((c) => c.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((c) => c.isNotEmpty)
        .toList();
    if (casti.isEmpty) return null;
    String? psc;
    var adresa = casti.skip(1).toList();
    if (adresa.isNotEmpty) {
      final m = RegExp(r'^(\d{3}) ?(\d{2})\s+(.+)$').firstMatch(adresa.last);
      if (m != null) {
        psc = '${m[1]} ${m[2]}';
        final obec = m[3]!;
        adresa = [...adresa.sublist(0, adresa.length - 1), if (!adresa.contains(obec)) obec];
      }
    }
    final cisteIc = ic?.replaceAll(RegExp(r'\D'), '');
    return UzivatelHonitby(
      nazev: casti.first,
      adresa: adresa.isEmpty ? null : adresa.join(', '),
      psc: psc,
      ic: cisteIc == null || cisteIc.isEmpty ? null : cisteIc,
    );
  }
}

/// Honitba z evidence NLI s přesnou hranicí.
class DetailHonitby {
  const DetailHonitby({
    required this.kod,
    required this.nazev,
    required this.tvar,
    this.vymeraHa,
    this.drzitel,
    this.uzivatel,
    this.zMapy = false,
  });

  final String kod;
  final String nazev;
  final Polygon tvar;
  final double? vymeraHa;
  final String? drzitel;
  final UzivatelHonitby? uzivatel;

  /// Tvar je jen obrys z mapy (přesnost asi 10 m) a chybí držitel i uživatel,
  /// protože přesná služba WFS neodpověděla.
  final bool zMapy;

  /// Obrysu z mapy chybí víc než desetina výměry, asi některá vzdálená část.
  bool get neuplna => zMapy && vymeraHa != null && tvar.plochaHa < vymeraHa! * 0.9;
}

/// Vyhledání a stažení konkrétní honitby (služby ServiceMap a WFS).
extension NliHonitby on NliKlient {
  /// Najde honitby podle části názvu nebo kódu (stejně jako portál NLI).
  Future<List<NavrhHonitby>> hledej(String fraze, {int pocet = 20}) async {
    final f = fraze.trim();
    if (f.length < 2) return const [];
    final odpoved = await _http
        .get(
          Uri.parse('${MapoveZdroje.nliServiceMap}/SuggestHoni')
              .replace(queryParameters: {'Count': '$pocet', 'Phrase': f}),
        )
        .timeout(NliKlient._casovyLimit);
    if (odpoved.statusCode != 200) throw ChybaNli('Vyhledávání NLI odpovědělo chybou ${odpoved.statusCode}.');
    return parsujNavrhy(utf8.decode(odpoved.bodyBytes));
  }

  static List<NavrhHonitby> parsujNavrhy(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final n in (data['Navrh'] as List? ?? const []))
        if ((n as Map)['userData'] case final Map u)
          NavrhHonitby(
            kod: '${u['suggestFirstRow'] ?? ''}'.trim(),
            nazev: '${u['suggestSecondRow'] ?? ''}'.replaceAll(RegExp(r'\s+'), ' ').trim(),
            obdelnik: _obdelnik(u['bbox']),
          ),
    ].where((n) => n.kod.isNotEmpty).toList();
  }

  /// Obdélník z vyhledávání je v systému Krovak (EPSG:5514), který je proti
  /// zeměpisné síti pootočený. Proto se převádějí všechny čtyři rohy.
  static Vyrez? _obdelnik(Object? bbox) {
    if (bbox
        case {'EpsgCode': 5514, 'Xmin': final num x1, 'Xmax': final num x2, 'Ymin': final num y1, 'Ymax': final num y2}
        when x1 < x2 && y1 < y2 && x2 < 0 && y2 < 0) {
      return Polygon([
        [
          for (final (x, y) in [(x1, y1), (x1, y2), (x2, y2), (x2, y1)]) zKrovaka(x.toDouble(), y.toDouble()),
        ],
      ]).obalka;
    }
    return null;
  }

  /// Přesná hranice a údaje honitby podle kódu (služba WFS NLI).
  Future<DetailHonitby?> detailHonitby(String kod) async {
    final filtr =
        '<fes:Filter xmlns:fes="http://www.opengis.net/fes/2.0"><fes:PropertyIsEqualTo>'
        '<fes:ValueReference>HONITBA</fes:ValueReference><fes:Literal>${_xml(kod)}</fes:Literal>'
        '</fes:PropertyIsEqualTo></fes:Filter>';
    final odpoved = await _http
        .get(
          Uri.parse(MapoveZdroje.nliWfs).replace(
            queryParameters: {
              'SERVICE': 'WFS',
              'VERSION': '2.0.0',
              'REQUEST': 'GetFeature',
              'TYPENAMES': MapoveZdroje.nliTypHonitby,
              'FILTER': filtr,
              'OUTPUTFORMAT': 'application/geo+json',
            },
          ),
        )
        .timeout(const Duration(seconds: 30));
    if (odpoved.statusCode != 200) throw ChybaNli('Služba NLI odpověděla chybou ${odpoved.statusCode}.');
    return parsujDetail(utf8.decode(odpoved.bodyBytes));
  }

  static String _xml(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

  /// GeoJSON z WFS je v EPSG:3857 (Web Mercator).
  static DetailHonitby? parsujDetail(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    final prvky = data['features'] as List? ?? const [];
    if (prvky.isEmpty) return null;
    final f = prvky.first as Map;
    final p = (f['properties'] as Map?) ?? const {};
    final tvar = _polygonZMercatoru(f['geometry'] as Map?);
    if (tvar == null) return null;
    String? text(String klic) {
      final v = '${p[klic] ?? ''}'.replaceAll(RegExp(r'\s+'), ' ').trim();
      return v.isEmpty ? null : v;
    }

    return DetailHonitby(
      kod: text('HONITBA') ?? '',
      nazev: text('NAZEVHONITBY') ?? text('HONITBA') ?? '',
      tvar: tvar,
      vymeraHa: (p['VYMERA_SA'] as num?)?.toDouble(),
      drzitel: text('DRZITELHONITBY'),
      uzivatel: UzivatelHonitby.zTextu(text('UZIVATELHONITBY'), ic: text('UZIVATEL_IC')),
    );
  }

  static Polygon? _polygonZMercatoru(Map? g) {
    if (g == null) return null;
    final souradnice = g['coordinates'] as List?;
    if (souradnice == null) return null;
    final polygony = switch (g['type']) {
      'Polygon' => [souradnice],
      'MultiPolygon' => souradnice,
      _ => const <dynamic>[],
    };
    const r = 6378137.0;
    final prstence = <List<Souradnice>>[];
    for (final poly in polygony) {
      for (final prsten in (poly as List)) {
        final body = <Souradnice>[
          for (final b in (prsten as List))
            (
              lat: (2 * math.atan(math.exp(((b as List)[1] as num) / r)) - math.pi / 2) * 180 / math.pi,
              lon: (b[0] as num) / r * 180 / math.pi,
            ),
        ];
        // GeoJSON opakuje první bod na konci, Polygon ho doplňuje sám.
        if (body.length > 1 && body.first == body.last) body.removeLast();
        if (body.length >= 3) prstence.add(body);
      }
    }
    return prstence.isEmpty ? null : Polygon(prstence);
  }

  /// Přesné obrysy všech honiteb ve výřezu (WFS). Pro uložení do offline oblasti.
  Future<List<Polygon>> obrysyWfs(Vyrez v) async {
    const r = 6378137.0;
    double x(double lon) => lon * math.pi / 180 * r;
    double y(double lat) => math.log(math.tan(math.pi / 4 + lat * math.pi / 360)) * r;
    final odpoved = await _http
        .get(
          Uri.parse(MapoveZdroje.nliWfs).replace(
            queryParameters: {
              'SERVICE': 'WFS',
              'VERSION': '2.0.0',
              'REQUEST': 'GetFeature',
              'TYPENAMES': MapoveZdroje.nliTypHonitby,
              'BBOX': [x(v.zapad), y(v.jih), x(v.vychod), y(v.sever)].map((c) => c.toStringAsFixed(0)).join(','),
              'OUTPUTFORMAT': 'application/geo+json',
            },
          ),
        )
        .timeout(const Duration(seconds: 120));
    if (odpoved.statusCode != 200) throw ChybaNli('Služba NLI odpověděla chybou ${odpoved.statusCode}.');
    return _wfsStranou(utf8.decode(odpoved.bodyBytes));
  }

  static Future<List<Polygon>> _wfsStranou(String json) => Isolate.run(() {
    final data = jsonDecode(json) as Map<String, dynamic>;
    return [
      for (final f in (data['features'] as List? ?? const []))
        if (_polygonZMercatoru((f as Map)['geometry'] as Map?) case final Polygon p) p,
    ];
  });

  /// Obrysy pro offline oblast: přesně z WFS, při chybě z mapy SVG.
  Future<List<Polygon>> obrysyProOffline(Vyrez v) async {
    try {
      final p = await obrysyWfs(v);
      if (p.isNotEmpty) return p;
    } on Exception {
      // Zkusíme mapu SVG.
    }
    final km = math.max(v.sirkaKm, v.vyskaKm);
    return obrysyVeVyrezu(v, metruNaPx: math.max(8, km * 1000 / 3500), vytrvale: true);
  }

  /// Stáhne honitbu pro uložení: přesný tvar z WFS, název s diakritikou
  /// z vyhledávání. Když WFS selže, složí se obrys z mapy: podle obdélníku
  /// z vyhledávání, a když nejde ani to, kolem místa [bod], kam uživatel klepl.
  Future<DetailHonitby> stahniHonitbu(String kod, {String? nazev, double? vymeraHa, Souradnice? bod}) async {
    // Oba dotazy běží zároveň, WFS bývá pomalá.
    final hledani = _navrh(kod);
    DetailHonitby? detail;
    try {
      detail = await detailHonitby(kod);
    } on Exception {
      // Zkusíme mapu.
    }
    final navrh = await hledani;
    final spravnyNazev = navrh?.nazev ?? nazev;
    if (detail != null) {
      return DetailHonitby(
        kod: kod,
        nazev: spravnyNazev ?? detail.nazev,
        tvar: detail.tvar,
        vymeraHa: detail.vymeraHa ?? vymeraHa,
        drzitel: detail.drzitel,
        uzivatel: detail.uzivatel,
      );
    }

    final obdelnik = navrh?.obdelnik;
    var zMapy = obdelnik == null ? null : await tvarVObdelniku(kod, obdelnik);
    if (zMapy == null && bod != null) {
      final tvar = await tvarHonitby(bod, kod: kod, vymeraHa: vymeraHa);
      if (tvar != null) zMapy = (tvar: tvar, vymeraHa: vymeraHa);
    }
    if (zMapy == null) throw const ChybaNli('Hranici této honitby teď NLI neposlal. Zkuste to za chvíli znovu.');
    return DetailHonitby(
      kod: kod,
      nazev: spravnyNazev ?? kod,
      tvar: zMapy.tvar,
      vymeraHa: vymeraHa ?? zMapy.vymeraHa,
      zMapy: true,
    );
  }

  /// Výsledek vyhledávání pro přesný kód, null při výpadku.
  Future<NavrhHonitby?> _navrh(String kod) async {
    try {
      return (await hledej(kod)).where((n) => n.kod == kod).firstOrNull;
    } on Exception {
      return null;
    }
  }
}
