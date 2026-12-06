import 'dart:math' as math;

/// Poloha slunce a měsíce, fáze a východ/západ měsíce. Počítá se v telefonu.
///
/// Převzato z algoritmů knihovny SunCalc (Vladimir Agafonkin, licence BSD-2),
/// které vycházejí z astronomických vzorců http://aa.quae.nl/en/reken/.
/// Přesnost pro východ a západ měsíce je řádově jednotky minut.

const _rad = math.pi / 180;
const _denMs = 86400000;
const _j1970 = 2440588;
const _j2000 = 2451545;
const _e = _rad * 23.4397; // sklon zemské osy

double _naDny(DateTime d) => d.millisecondsSinceEpoch / _denMs - 0.5 + _j1970 - _j2000;

double _rektascenze(double l, double b) =>
    math.atan2(math.sin(l) * math.cos(_e) - math.tan(b) * math.sin(_e), math.cos(l));

double _deklinace(double l, double b) =>
    math.asin(math.sin(b) * math.cos(_e) + math.cos(b) * math.sin(_e) * math.sin(l));

double _vyska(double h, double phi, double dec) =>
    math.asin(math.sin(phi) * math.sin(dec) + math.cos(phi) * math.cos(dec) * math.cos(h));

double _azimut(double h, double phi, double dec) =>
    math.atan2(math.sin(h), math.cos(h) * math.sin(phi) - math.tan(dec) * math.cos(phi));

double _hvezdnyCas(double d, double lw) => _rad * (280.16 + 360.9856235 * d) - lw;

double _refrakce(double h) {
  final v = h < 0 ? 0.0 : h;
  return 0.0002967 / math.tan(v + 0.00312536 / (v + 0.08901179));
}

({double dec, double ra}) _slunce(double d) {
  final m = _rad * (357.5291 + 0.98560028 * d);
  final c = _rad * (1.9148 * math.sin(m) + 0.02 * math.sin(2 * m) + 0.0003 * math.sin(3 * m));
  final l = m + c + _rad * 102.9372 + math.pi;
  return (dec: _deklinace(l, 0), ra: _rektascenze(l, 0));
}

/// Geocentrické souřadnice měsíce. Hlavní člen + největší poruchy (evekce,
/// variace, roční rovnice) podle Meeuse, přesnost cca 0,1–0,2°.
({double ra, double dec, double vzdalenost}) _mesic(double d) {
  final l = _rad * (218.316 + 13.176396 * d);
  final m = _rad * (134.963 + 13.064993 * d);
  final f = _rad * (93.272 + 13.229350 * d);
  final dd = _rad * (297.850 + 12.190749 * d); // střední elongace
  final ms = _rad * (357.529 + 0.98560028 * d); // anomálie slunce
  final delka =
      l +
      _rad *
          (6.289 * math.sin(m) +
              1.274 * math.sin(2 * dd - m) +
              0.658 * math.sin(2 * dd) +
              0.214 * math.sin(2 * m) -
              0.186 * math.sin(ms) -
              0.114 * math.sin(2 * f));
  final sirka =
      _rad * (5.128 * math.sin(f) + 0.281 * math.sin(m + f) + 0.278 * math.sin(m - f) + 0.173 * math.sin(2 * dd - f));
  final vzdalenost = 385001 - 20905 * math.cos(m) - 3699 * math.cos(2 * dd - m) - 2956 * math.cos(2 * dd);
  return (ra: _rektascenze(delka, sirka), dec: _deklinace(delka, sirka), vzdalenost: vzdalenost);
}

/// Výška slunce nad obzorem ve stupních (záporná = pod obzorem).
double vyskaSlunce(DateTime cas, double lat, double lon) {
  final d = _naDny(cas);
  final s = _slunce(d);
  final h = _hvezdnyCas(d, _rad * -lon) - s.ra;
  return _vyska(h, _rad * lat, s.dec) / _rad;
}

/// Výška měsíce nad obzorem ve stupních (pozorovaná: s paralaxou a refrakcí)
/// a azimut (0° = jih).
({double vyska, double azimut}) polohaMesice(DateTime cas, double lat, double lon) {
  final d = _naDny(cas);
  final c = _mesic(d);
  final phi = _rad * lat;
  final h = _hvezdnyCas(d, _rad * -lon) - c.ra;
  final geo = _vyska(h, phi, c.dec);
  final paralaxa = math.asin(6378.14 / c.vzdalenost);
  var vyska = geo - paralaxa * math.cos(geo);
  vyska += _refrakce(vyska);
  return (vyska: vyska / _rad, azimut: _azimut(h, phi, c.dec) / _rad);
}

/// Geocentrická výška měsíce ve stupních (pro výpočet východu a západu).
double _geoVyskaMesice(DateTime cas, double lat, double lon) {
  final d = _naDny(cas);
  final c = _mesic(d);
  final h = _hvezdnyCas(d, _rad * -lon) - c.ra;
  return _vyska(h, _rad * lat, c.dec) / _rad;
}

enum FazeMesice {
  nov('Nov'),
  dorustajiciSrpek('Dorůstající srpek'),
  prvniCtvrt('První čtvrť'),
  dorustajici('Dorůstající měsíc'),
  uplnek('Úplněk'),
  ubyvajici('Ubývající měsíc'),
  posledniCtvrt('Poslední čtvrť'),
  ubyvajiciSrpek('Ubývající srpek');

  const FazeMesice(this.nazev);
  final String nazev;
}

class OsvetleniMesice {
  const OsvetleniMesice({required this.osvetleno, required this.faze});

  /// Osvětlená část kotouče 0–1.
  final double osvetleno;

  /// Fáze 0–1: 0 nov, 0,25 první čtvrť, 0,5 úplněk, 0,75 poslední čtvrť.
  final double faze;

  bool get dorusta => faze < 0.5;

  FazeMesice get nazevFaze {
    final f = faze;
    if (f < 0.025 || f >= 0.975) return FazeMesice.nov;
    if (f < 0.225) return FazeMesice.dorustajiciSrpek;
    if (f < 0.275) return FazeMesice.prvniCtvrt;
    if (f < 0.475) return FazeMesice.dorustajici;
    if (f < 0.525) return FazeMesice.uplnek;
    if (f < 0.725) return FazeMesice.ubyvajici;
    if (f < 0.775) return FazeMesice.posledniCtvrt;
    return FazeMesice.ubyvajiciSrpek;
  }
}

OsvetleniMesice osvetleniMesice(DateTime cas) {
  final d = _naDny(cas);
  final s = _slunce(d);
  final m = _mesic(d);
  const vzdalenostSlunce = 149598000.0;
  final phi = math.acos(math.sin(s.dec) * math.sin(m.dec) + math.cos(s.dec) * math.cos(m.dec) * math.cos(s.ra - m.ra));
  final inc = math.atan2(vzdalenostSlunce * math.sin(phi), m.vzdalenost - vzdalenostSlunce * math.cos(phi));
  final uhel = math.atan2(
    math.cos(s.dec) * math.sin(s.ra - m.ra),
    math.sin(s.dec) * math.cos(m.dec) - math.cos(s.dec) * math.sin(m.dec) * math.cos(s.ra - m.ra),
  );
  return OsvetleniMesice(osvetleno: (1 + math.cos(inc)) / 2, faze: 0.5 + 0.5 * inc * (uhel < 0 ? -1 : 1) / math.pi);
}

class CasyMesice {
  const CasyMesice({this.vychod, this.zapad, this.staleNad = false, this.stalePod = false});

  final DateTime? vychod;
  final DateTime? zapad;
  final bool staleNad;
  final bool stalePod;
}

/// Východ a západ měsíce během kalendářního dne [den] v místním čase telefonu.
CasyMesice casyMesice(DateTime den, double lat, double lon) {
  final zacatek = DateTime(den.year, den.month, den.day);
  DateTime poHodinach(double h) => zacatek.add(Duration(milliseconds: (h * 3600000).round()));
  // Východ = horní okraj kotouče na obzoru: geocentrická výška
  // +0,125° (paralaxa 0,95° − refrakce 0,57° − poloměr 0,26°).
  const h0Mesic = 0.125;
  double vyska(double h) => _geoVyskaMesice(poHodinach(h), lat, lon) - h0Mesic;

  var h0 = vyska(0);
  double? vychod;
  double? zapad;
  var ye = 0.0;

  for (var i = 1.0; i <= 24; i += 2) {
    final h1 = vyska(i);
    final h2 = vyska(i + 1);
    final a = (h0 + h2) / 2 - h1;
    final b = (h2 - h0) / 2;
    final xe = -b / (2 * a);
    ye = (a * xe + b) * xe + h1;
    final diskr = b * b - 4 * a * h1;
    var koreny = 0;
    var x1 = 0.0;
    var x2 = 0.0;

    if (diskr >= 0) {
      final dx = math.sqrt(diskr) / (a.abs() * 2);
      x1 = xe - dx;
      x2 = xe + dx;
      if (x1.abs() <= 1) koreny++;
      if (x2.abs() <= 1) koreny++;
      if (x1 < -1) x1 = x2;
    }

    if (koreny == 1) {
      if (h0 < 0) {
        vychod = i + x1;
      } else {
        zapad = i + x1;
      }
    } else if (koreny == 2) {
      vychod = i + (ye < 0 ? x2 : x1);
      zapad = i + (ye < 0 ? x1 : x2);
    }

    if (vychod != null && zapad != null) break;
    h0 = h2;
  }

  return CasyMesice(
    vychod: vychod == null ? null : poHodinach(vychod),
    zapad: zapad == null ? null : poHodinach(zapad),
    staleNad: vychod == null && zapad == null && ye > 0,
    stalePod: vychod == null && zapad == null && ye <= 0,
  );
}
