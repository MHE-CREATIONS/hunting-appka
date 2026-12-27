/// Geometrie na mapě: výřez a polygon (hranice honitby) s převodem z a do GeoJSON.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'poloha.dart';

export 'poloha.dart' show Souradnice;

/// Obdélníkový výřez mapy ve stupních WGS 84.
class Vyrez {
  const Vyrez({required this.jih, required this.zapad, required this.sever, required this.vychod});

  factory Vyrez.kolem(Souradnice s, {required double km}) {
    final dLat = km / 111.32;
    final dLon = km / (111.32 * math.cos(s.lat * math.pi / 180));
    return Vyrez(jih: s.lat - dLat, zapad: s.lon - dLon, sever: s.lat + dLat, vychod: s.lon + dLon);
  }

  final double jih;
  final double zapad;
  final double sever;
  final double vychod;

  double get sirkaKm => (vychod - zapad) * 111.32 * math.cos((jih + sever) / 2 * math.pi / 180);
  double get vyskaKm => (sever - jih) * 111.32;

  bool obsahuje(Vyrez jiny) => jiny.jih >= jih && jiny.sever <= sever && jiny.zapad >= zapad && jiny.vychod <= vychod;

  Vyrez rozsir(double podil) {
    final dLat = (sever - jih) * podil;
    final dLon = (vychod - zapad) * podil;
    return Vyrez(jih: jih - dLat, zapad: zapad - dLon, sever: sever + dLat, vychod: vychod + dLon);
  }

  @override
  String toString() => 'Vyrez($jih, $zapad, $sever, $vychod)';
}

/// Polygon s jedním nebo více prstenci (vnější hranice, díry, další části).
/// Bod je uvnitř podle pravidla sudý/lichý, takže funguje i pro díry.
class Polygon {
  const Polygon(this.prstence);

  final List<List<Souradnice>> prstence;

  bool obsahuje(Souradnice b) {
    var uvnitr = false;
    for (final r in prstence) {
      for (var i = 0, j = r.length - 1; i < r.length; j = i++) {
        final a = r[i];
        final c = r[j];
        if ((a.lat > b.lat) != (c.lat > b.lat) && b.lon < (c.lon - a.lon) * (b.lat - a.lat) / (c.lat - a.lat) + a.lon) {
          uvnitr = !uvnitr;
        }
      }
    }
    return uvnitr;
  }

  /// Bod bezpečně uvnitř: střed nejširšího úseku na některé z vodorovných čar.
  Souradnice? get bodUvnitr {
    final o = obalka;
    Souradnice? nejlepsi;
    var sirka = 0.0;
    for (var i = 1; i < 10; i++) {
      final lat = o.jih + (o.sever - o.jih) * i / 10;
      final pruseciky = <double>[
        for (final r in prstence)
          for (var k = 0, j = r.length - 1; k < r.length; j = k++)
            if ((r[k].lat > lat) != (r[j].lat > lat))
              (r[j].lon - r[k].lon) * (lat - r[k].lat) / (r[j].lat - r[k].lat) + r[k].lon,
      ]..sort();
      for (var k = 0; k + 1 < pruseciky.length; k += 2) {
        final s = pruseciky[k + 1] - pruseciky[k];
        if (s > sirka) {
          sirka = s;
          nejlepsi = (lat: lat, lon: pruseciky[k] + s / 2);
        }
      }
    }
    return nejlepsi;
  }

  Vyrez get obalka {
    var jih = 90.0, zapad = 180.0, sever = -90.0, vychod = -180.0;
    for (final r in prstence) {
      for (final s in r) {
        jih = math.min(jih, s.lat);
        sever = math.max(sever, s.lat);
        zapad = math.min(zapad, s.lon);
        vychod = math.max(vychod, s.lon);
      }
    }
    return Vyrez(jih: jih, zapad: zapad, sever: sever, vychod: vychod);
  }

  /// Plocha v hektarech (přibližně, pro kontrolu s výměrou z NLI).
  double get plochaHa {
    var celkem = 0.0;
    for (final r in prstence) {
      if (r.length < 3) continue;
      final lat0 = r.first.lat * math.pi / 180;
      var s = 0.0;
      for (var i = 0; i < r.length; i++) {
        final a = r[i];
        final b = r[(i + 1) % r.length];
        s += (a.lon * b.lat - b.lon * a.lat);
      }
      celkem += s.abs() / 2 * 111320 * 111320 * math.cos(lat0) / 10000;
    }
    return celkem;
  }

  /// Souřadnice se zaokrouhlují na 6 míst (asi 10 cm). Hranice z NLI přesnější
  /// není a uložený text je zhruba poloviční.
  Map<String, dynamic> get geojsonGeometrie => {
    'type': 'Polygon',
    'coordinates': [
      for (final r in prstence)
        [
          for (final s in r) [_zaokrouhli(s.lon), _zaokrouhli(s.lat)],
          [_zaokrouhli(r.first.lon), _zaokrouhli(r.first.lat)],
        ],
    ],
  };

  static double _zaokrouhli(double v) => (v * 1e6).roundToDouble() / 1e6;

  String toGeojson() => jsonEncode(geojsonGeometrie);

  static Polygon zGeojson(String text) {
    final g = jsonDecode(text) as Map<String, dynamic>;
    final souradnice = g['coordinates'] as List;
    return Polygon([
      for (final r in souradnice)
        [for (final b in (r as List)) (lat: ((b as List)[1] as num).toDouble(), lon: (b[0] as num).toDouble())],
    ]);
  }
}

/// True, když se strany uzavřeného obvodu někde kříží (z ruky zakreslená
/// „osmička“). Takový tvar nemá jasný vnitřek ani plochu.
bool obvodSeKrizi(List<Souradnice> body) {
  double strana(Souradnice a, Souradnice b, Souradnice c) =>
      (b.lon - a.lon) * (c.lat - a.lat) - (b.lat - a.lat) * (c.lon - a.lon);
  final n = body.length;
  for (var i = 0; i < n; i++) {
    for (var j = i + 2; j < n; j++) {
      if (i == 0 && j == n - 1) continue; // sousední strany přes začátek obvodu
      final a = body[i], b = body[i + 1], c = body[j], d = body[(j + 1) % n];
      if (strana(a, b, c) * strana(a, b, d) < 0 && strana(c, d, a) * strana(c, d, b) < 0) return true;
    }
  }
  return false;
}
