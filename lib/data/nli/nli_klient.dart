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

  /// Honitby, které v bodě můžou být. Pozor: služba porovnává jen obdélník
  /// kolem honitby, takže vrací i sousední, a řadí je podle kódu. Která to
  /// opravdu je, zjistí [NliHonitby.honitbaVBode].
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
            'FEATURE_COUNT': '30',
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
    // Služba kreslí stejný počet pixelů na stupeň v obou směrech. Obrázek proto
    // musí mít stejný poměr stran jako výřez ve stupních (ne v kilometrech),
    // jinak mapu vycentruje a tvary by vyšly svisle zkreslené.
    final delka = vyrez.vychod - vyrez.zapad, sirka = vyrez.sever - vyrez.jih;
    final delsi = math.max(delka, sirka);
    final pxNaStupen = (vyrez.sirkaKm * 1000 / metruNaPx / delka).clamp(400 / delsi, 4000 / delsi);
    final sirkaPx = math.max(1, (delka * pxNaStupen).round());
    final vyskaPx = math.max(1, (sirka * pxNaStupen).round());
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
}

/// Honitba nalezená vyhledáváním NLI (název má správnou diakritiku).
class NavrhHonitby {
  const NavrhHonitby({required this.kod, required this.nazev, this.obdelnik});

  final String kod;
  final String nazev;

  /// Obdélník, ve kterém celá honitba leží.
  final ObdelnikKrovak? obdelnik;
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

/// Kontaktní osoba uživatele honitby. NLI ji zveřejňuje v otevřené službě WFS
/// u každé honitby, ne vždy vyplněnou. Funkci osoby (předseda, hospodář…) neuvádí.
class KontaktNli {
  const KontaktNli({this.jmeno, this.telefon, this.email});

  final String? jmeno;
  final String? telefon;
  final String? email;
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
    this.kontakt,
    this.zMapy = false,
  });

  final String kod;
  final String nazev;
  final Polygon tvar;
  final double? vymeraHa;
  final String? drzitel;
  final UzivatelHonitby? uzivatel;

  /// Null, když NLI nemá telefon ani e-mail.
  final KontaktNli? kontakt;

  /// Tvar je jen obrys z mapy (přesnost asi 10 m) a chybí držitel, uživatel i kontakt,
  /// protože přesná služba WFS neodpověděla.
  final bool zMapy;

  /// Totéž s jiným názvem (WFS vrací názvy bez části háčků).
  DetailHonitby sNazvem(String nazev) => DetailHonitby(
    kod: kod,
    nazev: nazev,
    tvar: tvar,
    vymeraHa: vymeraHa,
    drzitel: drzitel,
    uzivatel: uzivatel,
    kontakt: kontakt,
    zMapy: zMapy,
  );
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

  static ObdelnikKrovak? _obdelnik(Object? bbox) {
    if (bbox
        case {'EpsgCode': 5514, 'Xmin': final num x1, 'Xmax': final num x2, 'Ymin': final num y1, 'Ymax': final num y2}
        when x1 < x2 && y1 < y2 && x2 < 0 && y2 < 0) {
      return ObdelnikKrovak(x1.toDouble(), y1.toDouble(), x2.toDouble(), y2.toDouble());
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

    final telefon = text('UZIVATEL_TEL');
    final email = text('UZIVATEL_EMAIL');
    final jmeno = [?text('UZIVATEL_JMENO'), ?text('UZIVATEL_PRIJMENI')].join(' ');
    return DetailHonitby(
      kod: text('HONITBA') ?? '',
      nazev: text('NAZEVHONITBY') ?? text('HONITBA') ?? '',
      tvar: tvar,
      vymeraHa: (p['VYMERA_SA'] as num?)?.toDouble(),
      drzitel: text('DRZITELHONITBY'),
      uzivatel: UzivatelHonitby.zTextu(text('UZIVATELHONITBY'), ic: text('UZIVATEL_IC')),
      kontakt: telefon == null && email == null
          ? null
          : KontaktNli(jmeno: jmeno.isEmpty ? null : jmeno, telefon: telefon, email: email),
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
  /// z vyhledávání. Když WFS selže, použije se obrys z mapy.
  Future<DetailHonitby> stahniHonitbu(String kod, {String? nazev, double? vymeraHa}) async {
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
        kontakt: detail.kontakt,
      );
    }

    final obdelnik = navrh?.obdelnik;
    final zMapy = obdelnik == null ? null : await tvarZMapy(kod, obdelnik);
    if (zMapy == null) throw const ChybaNli('Hranici této honitby teď NLI neposlal. Zkuste to za chvíli znovu.');
    return DetailHonitby(
      kod: kod,
      nazev: spravnyNazev ?? kod,
      tvar: zMapy.tvar,
      vymeraHa: zMapy.vymeraHa ?? vymeraHa,
      zMapy: true,
    );
  }

  /// Obrys honitby z mapy. Mapa kódy honiteb neobsahuje, ale vyhledávání vrací
  /// přesný obdélník kolem honitby, takže se vybere tvar, který do něj sedí.
  /// Když žádný nesedí, vrátí null: radši nic než hranici souseda.
  Future<({Polygon tvar, double? vymeraHa})?> tvarZMapy(String kod, ObdelnikKrovak obdelnik) async {
    final vyrez = obdelnik.vyrez;
    final stred = (lat: (vyrez.jih + vyrez.sever) / 2, lon: (vyrez.zapad + vyrez.vychod) / 2);
    final (obrysy, info) = await (_obrysyProTvary(vyrez), honitbyVBode(stred)).wait;
    final vymera = info.where((h) => h.kod == kod).firstOrNull?.vymeraHa;

    final jeden = _sediciTvar(obrysy, obdelnik);
    if (jeden != null) return (tvar: jeden, vymeraHa: vymera);

    // Honitba z více částí: přijmeme ji, jen když všechno uvnitř obdélníku
    // dá dohromady přesně ten obdélník i výměru.
    final odchylka = _odchylka(vyrez);
    final casti = [
      for (final p in obrysy)
        if (obdelnik.obsahuje(ObdelnikKrovak.kolem(p), odchylka)) p,
    ];
    if (casti.length < 2 || vymera == null) return null;
    final tvar = Polygon([for (final c in casti) ...c.prstence]);
    final sedi = ObdelnikKrovak.kolem(tvar).shodny(obdelnik, odchylka) && (tvar.plochaHa - vymera).abs() < vymera * 0.1;
    return sedi ? (tvar: tvar, vymeraHa: vymera) : null;
  }

  /// Honitba, ve které bod opravdu leží, null = žádná tu není.
  Future<InfoHonitby?> honitbaVBode(Souradnice bod) async {
    final mozne = await honitbyVBode(bod);
    if (mozne.isEmpty) return null;
    final navrhy = await Future.wait([for (final h in mozne) _navrh(h.kod)]);
    final obdelniky = [for (final n in navrhy) ?n?.obdelnik];
    if (obdelniky.isEmpty) throw const ChybaNli('Služba NLI teď neodpovídá. Zkuste to za chvíli znovu.');

    final obrysy = await _obrysyProTvary(
      Polygon([
        for (final o in obdelniky)
          if (o.vyrez case final v) [(lat: v.jih, lon: v.zapad), (lat: v.sever, lon: v.vychod)],
      ]).obalka,
    );
    if (!obrysy.any((p) => p.obsahuje(bod))) return null;
    final neurcene = <InfoHonitby>[];
    for (final (i, h) in mozne.indexed) {
      final o = navrhy[i]?.obdelnik;
      final tvar = o == null ? null : _sediciTvar(obrysy, o);
      if (tvar == null) {
        neurcene.add(h);
      } else if (tvar.obsahuje(bod)) {
        return h;
      }
    }
    // Zbyla jediná možnost (třeba honitba z více částí).
    if (neurcene.length == 1) return neurcene.single;
    throw const ChybaNli('Nepodařilo se určit, která honitba tu je. Najděte ji podle názvu v seznamu honiteb.');
  }

  /// Obrysy s rezervou kolem, aby okraj výřezu žádný tvar neuřízl.
  Future<List<Polygon>> _obrysyProTvary(Vyrez vyrez) =>
      obrysyVeVyrezu(vyrez.rozsir(0.05), metruNaPx: _metruNaPx(vyrez), vytrvale: true);

  static double _metruNaPx(Vyrez v) => math.max(8, math.max(v.sirkaKm, v.vyskaKm) * 1000 / 2000);

  /// O kolik metrů se může tvar z mapy lišit: tři pixely, nejméně 30 m.
  static double _odchylka(Vyrez v) => math.max(30, 3 * _metruNaPx(v));

  static Polygon? _sediciTvar(List<Polygon> obrysy, ObdelnikKrovak obdelnik) {
    final odchylka = _odchylka(obdelnik.vyrez);
    // Hrubé síto ve stupních ušetří převod bodů vzdálených honiteb.
    final okoli = obdelnik.vyrez.rozsir(0.05);
    return obrysy
        .where((p) => okoli.obsahuje(p.obalka) && ObdelnikKrovak.kolem(p).shodny(obdelnik, odchylka))
        .firstOrNull;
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
