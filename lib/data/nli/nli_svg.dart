import 'package:xml/xml.dart';

import '../../core/geo.dart';

/// Převod odpovědi WMS služby NLI ve formátu SVG na obrysy honiteb.
///
/// Služba nevydává tvary honiteb jako data (GetFeatureInfo vrací jen kód,
/// název a výměru), ale mapu umí poslat jako vektorový obrázek SVG. Každá
/// honitba je v něm jedna cesta `<path>` v pixelech výřezu. Výřez známe, takže
/// pixely lze přepočítat zpět na zeměpisné souřadnice.
///
/// Struktura (ověřeno 28. 11. 2026, GeoMedia WebMap):
/// `<defs>` obsahuje `<path id=… d="M x y l dx dy …"/>`, skupina vrstvy pak
/// odkazuje na cesty přes `<use xlink:href="#id">`. Logo „© UHUL“ je jen text
/// ve skupině `_GWMLogo`, ten se ignoruje.
List<Polygon> parsujSvgHonitby(String svg, Vyrez vyrez, {required int sirkaPx, required int vyskaPx}) {
  final dokument = XmlDocument.parse(svg);
  final cesty = <String, String>{
    for (final p in dokument.findAllElements('path'))
      if (p.getAttribute('id') != null && p.getAttribute('d') != null) p.getAttribute('id')!: p.getAttribute('d')!,
  };

  // Jen cesty, na které odkazuje některá vrstva (ne logo ani pozadí).
  final pouzite = <String>[];
  for (final u in dokument.findAllElements('use')) {
    final odkaz = u.getAttribute('href', namespaceUri: 'http://www.w3.org/1999/xlink') ?? u.getAttribute('xlink:href');
    if (odkaz == null || !odkaz.startsWith('#')) continue;
    final id = odkaz.substring(1);
    if (cesty.containsKey(id) && !pouzite.contains(id)) pouzite.add(id);
  }

  final stupnuNaPxX = (vyrez.vychod - vyrez.zapad) / sirkaPx;
  final stupnuNaPxY = (vyrez.sever - vyrez.jih) / vyskaPx;
  Souradnice naSouradnice(double x, double y) =>
      (lat: vyrez.sever - y * stupnuNaPxY, lon: vyrez.zapad + x * stupnuNaPxX);

  return [
    for (final id in pouzite)
      Polygon([
        for (final prstenec in parsujSvgCestu(cesty[id]!))
          if (prstenec.length >= 3) [for (final (x, y) in prstenec) naSouradnice(x, y)],
      ]),
  ].where((p) => p.prstence.isNotEmpty).toList();
}

final _tokeny = RegExp(r'[MmLlHhVvZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?');

/// Rozloží SVG cestu na uzavřené prstence bodů (x, y) v pixelech.
/// Podporuje příkazy M, L, H, V, Z (velkými i malými písmeny), které služba
/// používá. Křivky (C, Q, A) se v hranicích honiteb nevyskytují.
List<List<(double, double)>> parsujSvgCestu(String d) {
  final tokeny = _tokeny.allMatches(d).map((m) => m.group(0)!).toList();
  final prstence = <List<(double, double)>>[];
  var aktualni = <(double, double)>[];
  var x = 0.0;
  var y = 0.0;
  var prikaz = 'M';
  var i = 0;

  double cislo() => double.parse(tokeny[i++]);
  bool jeCislo(int j) => j < tokeny.length && !RegExp(r'^[A-Za-z]$').hasMatch(tokeny[j]);

  void uzavri() {
    if (aktualni.isNotEmpty) prstence.add(aktualni);
    aktualni = [];
  }

  while (i < tokeny.length) {
    if (!jeCislo(i)) {
      prikaz = tokeny[i++];
      if (prikaz == 'Z' || prikaz == 'z') {
        uzavri();
        continue;
      }
    }
    switch (prikaz) {
      case 'M' || 'm':
        uzavri();
        final nx = cislo();
        final ny = cislo();
        x = prikaz == 'm' ? x + nx : nx;
        y = prikaz == 'm' ? y + ny : ny;
        aktualni.add((x, y));
        // Další dvojice po M jsou implicitně L (po m implicitně l).
        prikaz = prikaz == 'm' ? 'l' : 'L';
      case 'L':
        x = cislo();
        y = cislo();
        aktualni.add((x, y));
      case 'l':
        x += cislo();
        y += cislo();
        aktualni.add((x, y));
      case 'H':
        x = cislo();
        aktualni.add((x, y));
      case 'h':
        x += cislo();
        aktualni.add((x, y));
      case 'V':
        y = cislo();
        aktualni.add((x, y));
      case 'v':
        y += cislo();
        aktualni.add((x, y));
      default:
        // Neznámý příkaz: přeskočíme jeho čísla.
        while (jeCislo(i)) {
          i++;
        }
    }
  }
  uzavri();
  return prstence;
}
