/// Rozdělení hranic sousedních honiteb na vlastní a společné úseky.
///
/// Postup: každá hranice se rozdělí do čtvercové mřížky, takže hledání
/// nejbližšího souseda neprochází všechny body, a po sobě jdoucí úseky se
/// stejným sousedem se spojí do jedné čáry. Běží mimo hlavní vlákno.
library;

import 'dart:math' as math;

import 'geo.dart';

/// Úsek hranice jedné honitby nebo společné hranice dvou honiteb.
class UsekHranice {
  const UsekHranice({required this.body, required this.honitbaA, this.honitbaB});

  final List<Souradnice> body;
  final int honitbaA;

  /// Soused, se kterým je hranice společná (jinak null).
  final int? honitbaB;

  bool get spolecna => honitbaB != null;
}

/// Rozdělí hranice honiteb na vlastní úseky a společné úseky sousedních
/// honiteb. Společný úsek se vrátí jen jednou (u honitby s menším id), aby se
/// dal nakreslit dvoubarevně přerušovaně.
///
/// Hranice z NLI na sebe navazují, ale nemusí mít stejné lomové body, proto
/// se bod bere jako společný, když leží do [toleranceM] metrů od hranice
/// sousední honitby.
List<UsekHranice> rozdelHranice(Map<int, Polygon> honitby, {double toleranceM = 3}) {
  final vysledek = <UsekHranice>[];
  final ids = honitby.keys.toList()..sort();
  final mrizky = {for (final id in ids) id: _Mrizka(honitby[id]!)};
  final obalky = {for (final id in ids) id: honitby[id]!.obalka};

  for (final id in ids) {
    final sousede = [
      for (final jiny in ids)
        if (jiny != id && _prekryvaji(obalky[id]!, obalky[jiny]!)) jiny,
    ];
    for (final prstenec in honitby[id]!.prstence) {
      if (prstenec.length < 2) continue;
      final uzavreny = [...prstenec, if (!_stejne(prstenec.first, prstenec.last)) prstenec.first];
      // U každého úseku zjistíme souseda, se kterým ho honitba sdílí.
      final soused = <int?>[];
      for (var i = 0; i < uzavreny.length - 1; i++) {
        final a = uzavreny[i];
        final b = uzavreny[i + 1];
        final stred = (lat: (a.lat + b.lat) / 2, lon: (a.lon + b.lon) / 2);
        int? nalezeny;
        for (final s in sousede) {
          final m = mrizky[s]!;
          if (m.vzdalenostM(a) <= toleranceM && m.vzdalenostM(b) <= toleranceM && m.vzdalenostM(stred) <= toleranceM) {
            nalezeny = s;
            break;
          }
        }
        soused.add(nalezeny);
      }
      // Spojíme po sobě jdoucí úseky se stejným sousedem do čar.
      var zacatek = 0;
      for (var i = 1; i <= soused.length; i++) {
        if (i < soused.length && soused[i] == soused[zacatek]) continue;
        final s = soused[zacatek];
        final body = uzavreny.sublist(zacatek, i + 1);
        // Společný úsek kreslí jen honitba s menším id.
        if (s == null || id < s) vysledek.add(UsekHranice(body: body, honitbaA: id, honitbaB: s));
        zacatek = i;
      }
    }
  }
  return vysledek;
}

bool _stejne(Souradnice a, Souradnice b) => a.lat == b.lat && a.lon == b.lon;

bool _prekryvaji(Vyrez a, Vyrez b) {
  const rezerva = 0.001;
  return a.zapad - rezerva <= b.vychod &&
      b.zapad - rezerva <= a.vychod &&
      a.jih - rezerva <= b.sever &&
      b.jih - rezerva <= a.sever;
}

/// Úseky hranice rozdělené do mřížky, aby hledání nejbližšího úseku bylo rychlé.
class _Mrizka {
  _Mrizka(Polygon p) {
    for (final r in p.prstence) {
      for (var i = 0; i < r.length; i++) {
        final a = r[i];
        final b = r[(i + 1) % r.length];
        final usek = (a, b);
        final x0 = _bunka(math.min(a.lon, b.lon));
        final x1 = _bunka(math.max(a.lon, b.lon));
        final y0 = _bunka(math.min(a.lat, b.lat));
        final y1 = _bunka(math.max(a.lat, b.lat));
        for (var x = x0; x <= x1; x++) {
          for (var y = y0; y <= y1; y++) {
            (_bunky[(x, y)] ??= []).add(usek);
          }
        }
      }
    }
  }

  static const _velikost = 0.002; // asi 150–220 m
  final _bunky = <(int, int), List<(Souradnice, Souradnice)>>{};

  static int _bunka(double v) => (v / _velikost).floor();

  double vzdalenostM(Souradnice b) {
    final x = _bunka(b.lon);
    final y = _bunka(b.lat);
    var nejmensi = double.infinity;
    for (var dx = -1; dx <= 1; dx++) {
      for (var dy = -1; dy <= 1; dy++) {
        for (final (a, c) in _bunky[(x + dx, y + dy)] ?? const <(Souradnice, Souradnice)>[]) {
          nejmensi = math.min(nejmensi, _kUseku(b, a, c));
        }
      }
    }
    return nejmensi;
  }

  /// Vzdálenost bodu od úseku v metrech (rovinná aproximace, stačí na metry).
  static double _kUseku(Souradnice p, Souradnice a, Souradnice b) {
    final kx = 111320 * math.cos(p.lat * math.pi / 180);
    const ky = 110540.0;
    final ax = (a.lon - p.lon) * kx, ay = (a.lat - p.lat) * ky;
    final bx = (b.lon - p.lon) * kx, by = (b.lat - p.lat) * ky;
    final dx = bx - ax, dy = by - ay;
    final delka2 = dx * dx + dy * dy;
    var t = delka2 == 0 ? 0.0 : -(ax * dx + ay * dy) / delka2;
    t = t.clamp(0.0, 1.0);
    final x = ax + t * dx, y = ay + t * dy;
    return math.sqrt(x * x + y * y);
  }
}
