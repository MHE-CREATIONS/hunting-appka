import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

  test('z vyhledávání poradí uložit honitbu klepnutím do mapy', () async {
    final (nli, _) = klient(chybnych: 0);
    await expectLater(
      nli.stahniHonitbu('CZ5101110111'),
      throwsA(isA<ChybaNli>().having((e) => e.zprava, 'zprava', contains('klepnutím'))),
    );
  });
}
