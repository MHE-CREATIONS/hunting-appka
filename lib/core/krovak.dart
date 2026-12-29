/// Převod souřadnic z českého systému S-JTSK / Krovak East North (EPSG:5514)
/// na WGS 84, který používá GPS i mapa. Přesnost asi 1 m.
///
/// Vyhledávání NLI v něm vrací, kde honitba leží. Vzorce a parametry podle
/// EPSG: projekce 1041 (Krovak North Orientated), posun 5239.
library;

import 'dart:math' as math;

import 'geo.dart';

const _stupen = math.pi / 180;

Souradnice zKrovaka(double x, double y) {
  // Besselův elipsoid a konstanty projekce.
  const a = 6377397.155;
  const f = 1 / 299.1528128;
  const e2 = 2 * f - f * f;
  final e = math.sqrt(e2);
  const sirka0 = 49.5 * _stupen;
  const delka0 = (24 + 50 / 60) * _stupen;
  const alfa = 30.2881397527778 * _stupen;
  const s0 = 78.5 * _stupen;

  final sin0 = math.sin(sirka0);
  final b = math.sqrt(1 + e2 * math.pow(math.cos(sirka0), 4) / (1 - e2));
  final u0 = math.asin(sin0 / b);
  double pomer(double sirka) => math.pow((1 + e * math.sin(sirka)) / (1 - e * math.sin(sirka)), e * b / 2).toDouble();
  final t0 = math.tan(math.pi / 4 + u0 / 2) * pomer(sirka0) / math.pow(math.tan(math.pi / 4 + sirka0 / 2), b);
  final n = math.sin(s0);
  final r0 = 0.9999 * a * math.sqrt(1 - e2) / (1 - e2 * sin0 * sin0) / math.tan(s0);

  // Rovina → kužel → koule → elipsoid. Na jih a na západ jsou kladné hodnoty.
  final jih = -y, zapad = -x;
  final r = math.sqrt(jih * jih + zapad * zapad);
  final d = math.atan2(zapad, jih) / n;
  final s = 2 * (math.atan(math.pow(r0 / r, 1 / n) * math.tan(math.pi / 4 + s0 / 2)) - math.pi / 4);
  final u = math.asin(math.cos(alfa) * math.sin(s) - math.sin(alfa) * math.cos(s) * math.cos(d));
  final v = math.asin(math.cos(s) * math.sin(d) / math.cos(u));
  final delka = delka0 - v / b;
  var sirka = u;
  for (var i = 0; i < 6; i++) {
    sirka =
        2 * (math.atan(math.pow(math.tan(u / 2 + math.pi / 4) * pomer(sirka) / t0, 1 / b).toDouble()) - math.pi / 4);
  }

  // Bessel → prostorové souřadnice → posun na WGS 84 → zeměpisné souřadnice.
  final nn = a / math.sqrt(1 - e2 * math.pow(math.sin(sirka), 2));
  final px = nn * math.cos(sirka) * math.cos(delka);
  final py = nn * math.cos(sirka) * math.sin(delka);
  final pz = nn * (1 - e2) * math.sin(sirka);
  const vterina = _stupen / 3600;
  const rx = 4.998 * vterina, ry = 1.587 * vterina, rz = 5.261 * vterina, m = 1 + 3.56e-6;
  final wx = 570.8 + m * (px - rz * py + ry * pz);
  final wy = 85.7 + m * (rz * px + py - rx * pz);
  final wz = 462.8 + m * (-ry * px + rx * py + pz);

  const wa = 6378137.0;
  const wf = 1 / 298.257223563;
  const we2 = 2 * wf - wf * wf;
  final p = math.sqrt(wx * wx + wy * wy);
  var lat = math.atan2(wz, p * (1 - we2));
  for (var i = 0; i < 5; i++) {
    final wn = wa / math.sqrt(1 - we2 * math.pow(math.sin(lat), 2));
    lat = math.atan2(wz + we2 * wn * math.sin(lat), p);
  }
  return (lat: lat / _stupen, lon: math.atan2(wy, wx) / _stupen);
}

/// Opačný převod, z WGS 84 do Krovaka. Zpřesňuje odhad, dokud převod zpátky
/// nevrátí zadané místo (každý krok zmenší chybu asi sedmkrát).
({double x, double y}) doKrovaka(Souradnice s, {({double x, double y}) odhad = (x: -700000, y: -1000000)}) {
  var (:x, :y) = odhad;
  const metruNaStupen = 111320.0;
  for (var i = 0; i < 20; i++) {
    final ted = zKrovaka(x, y);
    final dx = (s.lon - ted.lon) * metruNaStupen * math.cos(s.lat * _stupen);
    final dy = (s.lat - ted.lat) * metruNaStupen;
    x += dx;
    y += dy;
    if (dx.abs() < 0.1 && dy.abs() < 0.1) break;
  }
  return (x: x, y: y);
}

/// Obdélník v metrech Krovaka. Vyhledávání NLI jím popisuje, kde honitba leží.
class ObdelnikKrovak {
  const ObdelnikKrovak(this.xMin, this.yMin, this.xMax, this.yMax);

  /// Nejmenší obdélník kolem tvaru.
  factory ObdelnikKrovak.kolem(Polygon p) {
    var xMin = double.infinity, yMin = double.infinity;
    var xMax = double.negativeInfinity, yMax = double.negativeInfinity;
    ({double x, double y})? minuly;
    for (final r in p.prstence) {
      for (final s in r) {
        // Sousední body jsou blízko, takže minulý je dobrý první odhad.
        final k = minuly == null ? doKrovaka(s) : doKrovaka(s, odhad: minuly);
        minuly = k;
        xMin = math.min(xMin, k.x);
        xMax = math.max(xMax, k.x);
        yMin = math.min(yMin, k.y);
        yMax = math.max(yMax, k.y);
      }
    }
    return ObdelnikKrovak(xMin, yMin, xMax, yMax);
  }

  final double xMin;
  final double yMin;
  final double xMax;
  final double yMax;

  /// Zeměpisný výřez, do kterého se obdélník celý vejde. Krovak je proti
  /// zeměpisné síti pootočený, proto se převádějí všechny čtyři rohy.
  Vyrez get vyrez => Polygon([
    [zKrovaka(xMin, yMin), zKrovaka(xMin, yMax), zKrovaka(xMax, yMax), zKrovaka(xMax, yMin)],
  ]).obalka;

  bool shodny(ObdelnikKrovak o, double odchylka) =>
      (xMin - o.xMin).abs() < odchylka &&
      (yMin - o.yMin).abs() < odchylka &&
      (xMax - o.xMax).abs() < odchylka &&
      (yMax - o.yMax).abs() < odchylka;

  bool obsahuje(ObdelnikKrovak o, double odchylka) =>
      o.xMin > xMin - odchylka && o.yMin > yMin - odchylka && o.xMax < xMax + odchylka && o.yMax < yMax + odchylka;
}
