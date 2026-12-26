import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lovecka_appka/core/krovak.dart';
import 'package:lovecka_appka/data/nli/nli_klient.dart';

const _utf8 = {'content-type': 'application/json; charset=utf-8'};

/// Chování při výpadku NLI, jaký nastal 26. 12. 2026: přesná služba WFS vracela
/// chybu 500 („Map Server Manager queue full“). Mapa navíc odmítala dotaz bez
/// rovnítka za prázdným parametrem STYLES.
void main() {
  const bod = (lat: 50.53, lon: 14.56);
  const hlaseni = '<?xml version="1.0"?><ServiceExceptionReport><ServiceException/></ServiceExceptionReport>';

  /// Čtverec uprostřed výřezu, okraje se nedotýká.
  String svg(Uri u) {
    final s = int.parse(u.queryParameters['WIDTH']!);
    final v = int.parse(u.queryParameters['HEIGHT']!);
    return '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"><defs>'
        '<path id="a" d="M${s * 0.3} ${v * 0.3}H${s * 0.7}V${v * 0.7}H${s * 0.3}Z"/></defs>'
        '<use xlink:href="#a"/></svg>';
  }

  /// Klient, kterému mapa začne odpovídat až po [chybnych] hlášeních.
  (NliKlient, List<String>) klient({required int chybnych}) {
    final servery = <String>[];
    final nli = NliKlient(
      pauzaMeziPokusy: Duration.zero,
      klient: MockClient((dotaz) async {
        final cesta = dotaz.url.path;
        if (cesta.contains('wfs')) return http.Response('Map Server Manager queue full', 500);
        if (cesta.contains('SuggestHoni')) {
          return http.Response.bytes(
            utf8.encode('{"Navrh":[{"userData":{"suggestFirstRow":"CZ5101110111","suggestSecondRow":"Dubá-Deštná"}}]}'),
            200,
          );
        }
        servery.add(dotaz.url.host);
        if (!dotaz.url.query.contains('STYLES=&')) return http.Response(hlaseni, 200);
        return http.Response(servery.length <= chybnych ? hlaseni : svg(dotaz.url), 200);
      }),
    );
    return (nli, servery);
  }

  test('když WFS i první mapa selžou, honitba se uloží ze záložní adresy', () async {
    final (nli, servery) = klient(chybnych: 1);
    final d = await nli.stahniHonitbu('CZ5101110111', vymeraHa: 1400, bod: bod);
    expect(d.nazev, 'Dubá-Deštná');
    expect(d.zMapy, isTrue);
    expect(d.tvar.obsahuje(bod), isTrue);
    expect(servery, ['gp.nli.gov.cz', 'geoportal.nli.gov.cz']);
  });

  test('honitba ze dvou částí se spojí, sousední cizí honitba ne', () async {
    // Tři čtverce vedle sebe: klepnutá část, cizí honitba a druhá část.
    String ctverec(String id, int s, double x) =>
        '<path id="$id" d="M${s * x} ${s * 0.45}h${s * 0.1}v${s * 0.1}h-${s * 0.1}Z"/>';
    final nli = NliKlient(
      pauzaMeziPokusy: Duration.zero,
      klient: MockClient((dotaz) async {
        final q = dotaz.url.queryParameters;
        if (q['REQUEST'] == 'GetFeatureInfo') {
          final lon = double.parse(q['BBOX']!.split(',')[1]);
          final kod = lon > bod.lon + 0.03 ? 'CZ5101110111' : 'CZ5101110999';
          return http.Response('{"features":[{"properties":{"Označení":"$kod"}}]}', 200, headers: _utf8);
        }
        final s = int.parse(q['WIDTH']!);
        return http.Response(
          '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"><defs>'
          '${ctverec('a', s, 0.45)}${ctverec('b', s, 0.58)}${ctverec('c', s, 0.72)}</defs>'
          '<use xlink:href="#a"/><use xlink:href="#b"/><use xlink:href="#c"/></svg>',
          200,
        );
      }),
    );
    // Výřez má 12 × 12 km, takže každý čtverec má asi 144 ha.
    final tvar = await nli.tvarHonitby(bod, kod: 'CZ5101110111', vymeraHa: 1400);
    expect(tvar!.prstence, hasLength(2));
    expect(tvar.plochaHa, closeTo(287, 5));
    expect(tvar.obsahuje(bod), isTrue);
  });

  test('po třech neúspěších řekne, že server hranici neposlal', () async {
    final (nli, servery) = klient(chybnych: 99);
    await expectLater(
      nli.stahniHonitbu('CZ5101110111', vymeraHa: 1400, bod: bod),
      throwsA(isA<ChybaNli>().having((e) => e.zprava, 'zprava', contains('neposlal'))),
    );
    expect(servery, hasLength(3));
  });

  test('z vyhledávání se honitba složí z mapy podle obdélníku', () async {
    // Obdélník Dubé-Deštné ze skutečné odpovědi NLI (26. 12. 2026).
    const navrh =
        '{"Navrh":[{"userData":{"bbox":{"EpsgCode":5514,"Xmax":-725232.67,"Xmin":-731337.07,'
        '"Ymax":-993049.84,"Ymin":-997872.18},"suggestFirstRow":"CZ5101110111","suggestSecondRow":"Dubá-Deštná"}}]}';
    final nli = NliKlient(
      pauzaMeziPokusy: Duration.zero,
      klient: MockClient((dotaz) async {
        if (dotaz.url.path.contains('wfs')) return http.Response('Map Server Manager queue full', 500);
        if (dotaz.url.path.contains('SuggestHoni')) return http.Response(navrh, 200, headers: _utf8);
        final q = dotaz.url.queryParameters;
        if (q['REQUEST'] == 'GetFeatureInfo') {
          // Západní polovina patří hledané honitbě, východní sousedovi.
          final kod = double.parse(q['BBOX']!.split(',')[1]) < 14.53 ? 'CZ5101110111' : 'CZ5101110999';
          return http.Response(
            '{"features":[{"properties":{"Označení":"$kod","Výměra (ha)":"1400"}}]}',
            200,
            headers: _utf8,
          );
        }
        final s = int.parse(q['WIDTH']!), v = int.parse(q['HEIGHT']!);
        String ctverec(String id, double x, double y) =>
            '<path id="$id" d="M${s * x} ${v * y}h${s * 0.2}v${v * 0.2}h-${s * 0.2}Z"/>';
        // Dvě části honitby, soused a honitba, která z obdélníku přesahuje.
        return http.Response(
          '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink"><defs>'
          '${ctverec('a', 0.2, 0.2)}${ctverec('b', 0.2, 0.6)}${ctverec('c', 0.6, 0.4)}${ctverec('d', -0.1, 0.4)}</defs>'
          '<use xlink:href="#a"/><use xlink:href="#b"/><use xlink:href="#c"/><use xlink:href="#d"/></svg>',
          200,
        );
      }),
    );
    final d = await nli.stahniHonitbu('CZ5101110111');
    expect(d.nazev, 'Dubá-Deštná');
    expect(d.zMapy, isTrue);
    expect(d.vymeraHa, 1400);
    expect(d.tvar.prstence, hasLength(2));
    expect(d.neuplna, isTrue);
  });

  test('převod z Krovaka odpovídá knihovně PROJ', () {
    // pyproj 5514 → 4326, transformace S-JTSK to WGS 84 (1).
    final a = zKrovaka(-731337.06945, -993049.83673);
    expect(a.lat, closeTo(50.54651357982669, 1e-6));
    expect(a.lon, closeTo(14.48551735080576, 1e-6));
    final b = zKrovaka(-725232.67187, -997872.177436);
    expect(b.lat, closeTo(50.51095545884639, 1e-6));
    expect(b.lon, closeTo(14.579995907538116, 1e-6));
  });
}
