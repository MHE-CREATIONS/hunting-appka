import 'package:flutter_test/flutter_test.dart';
import 'package:lovecka_appka/core/geo.dart';
import 'package:lovecka_appka/data/nli/nli_klient.dart';
import 'package:lovecka_appka/data/nli/nli_svg.dart';

/// Zkrácená skutečná odpověď služby NLI (GetMap, image/svg+xml, 28. 11. 2026).
const _svg = '''<?xml version="1.0" encoding="UTF-8"?>
<svg xml:space="preserve" id="gwmroot" viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
<defs id="gwmdefs">
<path id="a1" d="M10.00 10.00l 40.00 .00 .00 40.00-40.00 .00Z"/>
<path id="a2" d="M50 10 L90 10 L90 50 L50 50 z M60 20l10 0 0 10-10 0z"/>
<path id="nepouzita" d="M0 0l1 1 1 1"/>
</defs>
<g id="_GWMAll">
<rect id="gwmbg" x="-5000" y="-5000" width="10500" height="10500"/>
<g id="16"><use xlink:href="#a1" class="GWMFill"/><use xlink:href="#a1" class="x"/><use xlink:href="#a2"/></g>
<g id="_GWMLogo"><text id="gwmlogo" x="1000" y="0">© UHUL</text></g>
</g></svg>''';

void main() {
  const vyrez = Vyrez(jih: 49.0, zapad: 16.0, sever: 49.1, vychod: 16.1);

  test('SVG z NLI: cesty se převedou na polygony ve stupních', () {
    final polygony = parsujSvgHonitby(_svg, vyrez, sirkaPx: 100, vyskaPx: 100);
    expect(polygony, hasLength(2)); // nepoužitá cesta a logo se ignorují

    final a1 = polygony.first;
    expect(a1.prstence.single, hasLength(4));
    expect(a1.prstence.single.first.lat, closeTo(49.09, 1e-9)); // y=10 -> 0,01° od severu
    expect(a1.prstence.single.first.lon, closeTo(16.01, 1e-9));
    expect(a1.obsahuje((lat: 49.07, lon: 16.03)), isTrue);
    expect(a1.obsahuje((lat: 49.07, lon: 16.07)), isFalse);

    // Druhá honitba má díru (nehonební pozemek).
    final a2 = polygony[1];
    expect(a2.prstence, hasLength(2));
    expect(a2.obsahuje((lat: 49.07, lon: 16.08)), isTrue);
    expect(a2.obsahuje((lat: 49.075, lon: 16.065)), isFalse, reason: 'bod v díře');
  });

  test('relativní i absolutní příkazy cesty', () {
    final r = parsujSvgCestu('M1 1h2v2H1V1zm5 5l1 0-.5 1z');
    expect(r, hasLength(2));
    expect(r[0], [(1.0, 1.0), (3.0, 1.0), (3.0, 3.0), (1.0, 3.0), (1.0, 1.0)]);
    expect(r[1], [(6.0, 6.0), (7.0, 6.0), (6.5, 7.0)]);
  });

  test('GetFeatureInfo: kód, název a výměra', () {
    final info = NliKlient.parsujInfo('''
{"type":"FeatureCollection","features":[{"layerName":"Honitby_hranice","type":"Feature",
"properties":{"Označení":"CZ6209110005","Název":"Plástky  Jehnice","Výměra (ha)":"934"}}]}''');
    expect(info.single.kod, 'CZ6209110005');
    expect(info.single.nazev, 'Plástky Jehnice');
    expect(info.single.vymeraHa, 934);
  });

  test('polygon se uloží a načte jako GeoJSON a spočítá plochu', () {
    const p = Polygon([
      [(lat: 49.0, lon: 16.0), (lat: 49.0, lon: 16.01), (lat: 49.01, lon: 16.01), (lat: 49.01, lon: 16.0)],
    ]);
    final zpet = Polygon.zGeojson(p.toGeojson());
    expect(zpet.prstence.single.first, p.prstence.single.first);
    // 0,01° × 0,01° na 49° s. š. je cca 1,113 km × 0,730 km = 81 ha.
    expect(p.plochaHa, closeTo(81, 2));
  });
}
