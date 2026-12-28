import 'dart:math' as math;

/// Časy slunce pro jeden den a místo. Počítá se přímo v telefonu,
/// takže funguje i bez signálu.
///
/// Hodnota `null` znamená, že daný jev ten den nenastane (polární den/noc).
/// Časy jsou v UTC, pro zobrazení je převeďte `toLocal()`.
class SlunecniCasy {
  const SlunecniCasy({required this.poledne, this.obcanskyUsvit, this.vychod, this.zapad, this.obcanskySoumrak});

  /// Začátek občanského svítání (slunce 6° pod obzorem).
  final DateTime? obcanskyUsvit;
  final DateTime? vychod;
  final DateTime poledne;
  final DateTime? zapad;

  /// Konec občanského soumraku (slunce 6° pod obzorem).
  final DateTime? obcanskySoumrak;
}

/// Výpočet podle zjednodušené rovnice východu slunce (přesnost cca ±2 min
/// ve střední Evropě), viz https://en.wikipedia.org/wiki/Sunrise_equation.
///
/// [datum] určuje kalendářní den (bere se jeho rok, měsíc a den),
/// [lat] a [lon] jsou zeměpisná šířka a délka ve stupních (východ kladně).
SlunecniCasy vypoctiSlunce(DateTime datum, double lat, double lon) {
  const rad = math.pi / 180;
  // Juliánské datum pro poledne UTC daného dne.
  final polednUtc = DateTime.utc(datum.year, datum.month, datum.day, 12);
  final jd = polednUtc.millisecondsSinceEpoch / 86400000 + 2440587.5;
  final n = (jd - 2451545.0 + 0.0008).roundToDouble();

  final jHvezdne = n - lon / 360;
  final m = (357.5291 + 0.98560028 * jHvezdne) % 360;
  final c = 1.9148 * math.sin(m * rad) + 0.0200 * math.sin(2 * m * rad) + 0.0003 * math.sin(3 * m * rad);
  final lambda = (m + c + 180 + 102.9372) % 360;
  final jTranzit = 2451545.0 + jHvezdne + 0.0053 * math.sin(m * rad) - 0.0069 * math.sin(2 * lambda * rad);
  final sinDelta = math.sin(lambda * rad) * math.sin(23.4397 * rad);
  final cosDelta = math.cos(math.asin(sinDelta));

  DateTime zJd(double j) => DateTime.fromMillisecondsSinceEpoch(((j - 2440587.5) * 86400000).round(), isUtc: true);

  (DateTime?, DateTime?) proVysku(double vyskaStupne) {
    final cosOmega = (math.sin(vyskaStupne * rad) - math.sin(lat * rad) * sinDelta) / (math.cos(lat * rad) * cosDelta);
    if (cosOmega < -1 || cosOmega > 1) return (null, null);
    final omega = math.acos(cosOmega) / rad;
    return (zJd(jTranzit - omega / 360), zJd(jTranzit + omega / 360));
  }

  // -0,833° = refrakce + poloměr slunečního kotouče.
  final (vychod, zapad) = proVysku(-0.833);
  final (usvit, soumrak) = proVysku(-6);

  return SlunecniCasy(
    obcanskyUsvit: usvit,
    vychod: vychod,
    poledne: zJd(jTranzit),
    zapad: zapad,
    obcanskySoumrak: soumrak,
  );
}

/// Výška slunce nad obzorem a jeho azimut od severu po směru hodin, ve stupních.
/// Zjednodušený výpočet s chybou do půl stupně.
({double vyska, double azimut}) polohaSlunce(DateTime cas, double lat, double lon) {
  const rad = math.pi / 180;
  final n = cas.toUtc().millisecondsSinceEpoch / 86400000 + 2440587.5 - 2451545.0;
  final m = (357.528 + 0.9856003 * n) * rad;
  final delka = (280.460 + 0.9856474 * n + 1.915 * math.sin(m) + 0.020 * math.sin(2 * m)) * rad;
  const sklonOsy = 23.439 * rad;
  final deklinace = math.asin(math.sin(sklonOsy) * math.sin(delka));
  final rektascenze = math.atan2(math.cos(sklonOsy) * math.sin(delka), math.cos(delka));
  final hvezdnyCas = (280.46062 + 360.98564737 * n + lon) * rad;
  final h = hvezdnyCas - rektascenze;
  final f = lat * rad;
  final vyska = math.asin(math.sin(f) * math.sin(deklinace) + math.cos(f) * math.cos(deklinace) * math.cos(h));
  final azimut = math.atan2(-math.sin(h), math.tan(deklinace) * math.cos(f) - math.sin(f) * math.cos(h));
  return (vyska: vyska / rad, azimut: (azimut / rad + 360) % 360);
}
