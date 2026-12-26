import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lovecka_appka/core/krovak.dart';
import 'package:lovecka_appka/data/nli/nli_klient.dart';

const _hlavicky = {'content-type': 'application/json; charset=utf-8'};
const _duba = 'CZ5101110111';

/// Obdélník Dubé-Deštné ze skutečné odpovědi NLI (26. 12. 2026).
const _navrhDuba =
    '{"Navrh":[{"userData":{"bbox":{"EpsgCode":5514,"Xmax":-725232.671872139,"Xmin":-731337.06945228577,'
    '"Ymax":-993049.83672904968,"Ymin":-997872.17743587494},'
    '"suggestFirstRow":"CZ5101110111","suggestSecondRow":"Dubá-Deštná"}}]}';

/// Chování při výpadku NLI, jaký nastal 26. 12. 2026: přesná služba WFS vracela
/// chybu 500 („Map Server Manager queue full“). Mapa navíc odmítala dotaz bez
/// rovnítka za prázdným parametrem STYLES.
void main() {
  const hlaseni = '<?xml version="1.0"?><ServiceExceptionReport><ServiceException/></ServiceExceptionReport>';
  // Skutečná mapa okolí Dubé, výřez 50,40–50,62° s. š., 14,33–14,67° v. d.
  final mapa = utf8.decode(gzip.decode(File('test/data/nli_duba.svg.gz').readAsBytesSync()));

  /// Vystřihne ze skutečné mapy požadovaný výřez, stejně jako server: stejně
  /// pixelů na stupeň v obou směrech, na střed obrázku.
  String vyrizni(Map<String, String> q) {
    final [jih, zapad, sever, vychod] = q['BBOX']!.split(',').map(double.parse).toList();
    final sirka = int.parse(q['WIDTH']!), vyska = int.parse(q['HEIGHT']!);
    final px = [sirka / (vychod - zapad), vyska / (sever - jih)].reduce((a, b) => a < b ? a : b);
    const pxMapy = 2000 / 0.34;
    final m = px / pxMapy;
    final levy = (zapad + vychod) / 2 - sirka / 2 / px, horni = (jih + sever) / 2 + vyska / 2 / px;
    // Velká písmena jsou souřadnice v obrázku, malá posun od minulého bodu.
    return mapa.replaceAllMapped(RegExp(r' d="([^"]*)"'), (cesta) {
      final body = RegExp(r'([MLl])([^MLlZz]*)').allMatches(cesta[1]!).map((usek) {
        final cisla = [for (final n in RegExp(r'-?(\d+\.?\d*|\.\d+)').allMatches(usek[2]!)) double.parse(n[0]!)];
        return usek[1]! +
            [
              for (final (i, n) in cisla.indexed)
                (usek[1] == 'l'
                        ? n * m
                        : i.isEven
                        ? (14.33 + n / pxMapy - levy) * px
                        : (horni - (50.68 - n / pxMapy)) * px)
                    .toStringAsFixed(5),
            ].join(' ');
      });
      return ' d="${body.join()}Z"';
    });
  }

  /// Klient, kterému mapa začne odpovídat až po [chybnych] hlášeních.
  (NliKlient, List<String>) klient({int chybnych = 0, String navrh = _navrhDuba, String? info}) {
    final servery = <String>[];
    final nli = NliKlient(
      pauzaMeziPokusy: Duration.zero,
      klient: MockClient((dotaz) async {
        if (dotaz.url.path.contains('wfs')) return http.Response('Map Server Manager queue full', 500);
        if (dotaz.url.path.contains('SuggestHoni')) return http.Response(navrh, 200, headers: _hlavicky);
        if (!dotaz.url.query.contains('STYLES=&')) return http.Response(hlaseni, 200);
        final q = dotaz.url.queryParameters;
        if (q['REQUEST'] == 'GetFeatureInfo') {
          // Sousední honitba je první, server řadí podle kódu.
          return http.Response(
            info ??
                '{"features":['
                    '{"properties":{"Označení":"CZ5101109102","Název":"Drchlava","Výměra (ha)":"2512"}},'
                    '{"properties":{"Označení":"$_duba","Název":"Dubá-Deštná","Výměra (ha)":"1400"}}]}',
            200,
            headers: _hlavicky,
          );
        }
        servery.add(dotaz.url.host);
        return http.Response(servery.length <= chybnych ? hlaseni : vyrizni(q), 200, headers: _hlavicky);
      }),
    );
    return (nli, servery);
  }

  test('při výpadku WFS se uloží obrys z mapy, a to právě hledaná honitba', () async {
    final (nli, servery) = klient(chybnych: 1);
    final d = await nli.stahniHonitbu(_duba);
    expect(d.nazev, 'Dubá-Deštná');
    expect(d.zMapy, isTrue);
    expect(d.vymeraHa, 1400);
    expect(d.tvar.plochaHa, closeTo(1445, 15));
    expect(servery, ['gp.nli.gov.cz', 'geoportal.nli.gov.cz']);
  });

  test('klepnutí najde honitbu, ve které bod leží, ne první ze seznamu', () async {
    final (nli, _) = klient();
    expect((await nli.honitbaVBode((lat: 50.53, lon: 14.53)))?.kod, _duba);
  });

  test('po třech neúspěších řekne, že server hranici neposlal', () async {
    final (nli, servery) = klient(chybnych: 99);
    await expectLater(nli.stahniHonitbu(_duba), throwsA(anything));
    expect(servery, hasLength(3));
  });

  test('když do obdélníku žádný tvar nesedí, neuloží se nic', () async {
    final (nli, _) = klient(navrh: _navrhDuba.replaceFirst('-993049', '-993549'));
    await expectLater(nli.stahniHonitbu(_duba), throwsA(isA<ChybaNli>()));
  });

  test('převod z Krovaka a zpět odpovídá knihovně PROJ', () {
    // pyproj 5514 → 4326, transformace S-JTSK to WGS 84 (1).
    final a = zKrovaka(-731337.06945, -993049.83673);
    expect(a.lat, closeTo(50.54651357982669, 1e-6));
    expect(a.lon, closeTo(14.48551735080576, 1e-6));
    final b = zKrovaka(-725232.67187, -997872.177436);
    expect(b.lat, closeTo(50.51095545884639, 1e-6));
    expect(b.lon, closeTo(14.579995907538116, 1e-6));
    final zpet = doKrovaka(b);
    expect(zpet.x, closeTo(-725232.67, 0.5));
    expect(zpet.y, closeTo(-997872.18, 0.5));
  });
}
