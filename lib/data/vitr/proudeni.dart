/// Odhad místního proudění větru: předpověď pro širší okolí se přepočítá podle
/// tvaru terénu, lesa a denní doby.
///
/// Čtyři vlivy, vždy nejjednodušším vztahem, který se v oboru používá:
///  1. Obtékání terénu: přes hřeben vítr zrychlí, v údolí zeslábne a stáčí se
///     podél něj. Lineární model proudění zachovávající hmotu, v jasné noci
///     s klidným vzduchem kopce spíš obtéká.
///  2. Závětří za kopcem a za lesem podle úhlu, pod kterým je překážka proti
///     větru vidět (Winstralův index chráněnosti).
///  3. Les: u země v porostu je vítr slabý.
///  4. Proudění od teploty: v noci studený vzduch stéká po svahu a údolím dolů,
///     na slunci stoupá vzhůru. Vztah stejný jako v modelu WindNinja.
///
/// Je to odhad. Neumí víry za hřebenem, jednotlivé nárazy ani mýtiny menší než
/// buňka mřížky.
///
/// Osy všude v souboru: x na východ, y na jih (jako řádky mřížky).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import '../../core/astro/slunce.dart';
import '../../core/fourier.dart';
import 'oblast.dart';

const _n = OblastVetru.bodu;

/// Terén území připravený k výpočtu. Připravuje se jednou ([pripravTeren]),
/// vítr pro další hodinu už je pak otázka milisekund.
class TerenVetru {
  const TerenVetru._({
    required this.bunkaM,
    required this.povrch,
    required this.vyska,
    required this.porost,
    required this.gxx,
    required this.gxy,
    required this.gyy,
    required this.sklonX,
    required this.sklonY,
    required this.podHrebenem,
  });

  final double bunkaM;

  /// Nadmořská výška terénu a terénu s porostem (m), výška porostu (m).
  final Float32List vyska;
  final Float32List povrch;
  final Float32List porost;

  /// Odezva proudění na terén: změna větru = G · vítr.
  final Float32List gxx;
  final Float32List gxy;
  final Float32List gyy;

  /// Stoupání terénu v širším okolí. Na dně údolí míří podél údolí vzhůru.
  final Float32List sklonX;
  final Float32List sklonY;

  /// O kolik metrů je místo níž než nejvyšší bod v okolí.
  final Float32List podHrebenem;
}

/// Připraví terén z výšek [vyska] a výšek porostu [porost] (m, po řádcích od
/// severu). Trvá desítky milisekund, volat v samostatném vlákně.
TerenVetru pripravTeren(({Float32List vyska, Float32List porost, double bunkaM}) vstup) {
  final (:vyska, :porost, :bunkaM) = vstup;
  assert(vyska.length == _n * _n && porost.length == _n * _n);

  // Les z jednotlivých bodů je zrnitý, průměr 3 × 3 ho vyhladí.
  final les = _rozmaz(porost, 1);
  final povrch = Float32List(_n * _n);
  for (var i = 0; i < povrch.length; i++) {
    povrch[i] = vyska[i] + les[i];
  }

  final (gxx, gxy, gyy) = _odezvaTerenu(vyska, bunkaM);

  // Součet sklonů v různém měřítku: na svahu rozhoduje ten místní, na dně
  // údolí je nulový a převáží sklon údolí jako celku.
  final sklonX = Float32List(_n * _n), sklonY = Float32List(_n * _n);
  for (final (metru, vaha) in const [(50.0, 1.0), (250.0, 1.5), (700.0, 3.0)]) {
    final h = _rozmaz(_rozmaz(vyska, _bunek(metru / 2, bunkaM)), _bunek(metru / 2, bunkaM));
    for (var y = 0; y < _n; y++) {
      for (var x = 0; x < _n; x++) {
        final p = y * _n + x;
        final z = math.max(x - 1, 0), v = math.min(x + 1, _n - 1);
        final s = math.max(y - 1, 0), j = math.min(y + 1, _n - 1);
        sklonX[p] += vaha * (h[y * _n + v] - h[y * _n + z]) / ((v - z) * bunkaM);
        sklonY[p] += vaha * (h[j * _n + x] - h[s * _n + x]) / ((j - s) * bunkaM);
      }
    }
  }

  final nejvyssi = _maximum(vyska, _bunek(600, bunkaM));
  for (var i = 0; i < nejvyssi.length; i++) {
    nejvyssi[i] -= vyska[i];
  }

  return TerenVetru._(
    bunkaM: bunkaM,
    vyska: vyska,
    povrch: povrch,
    porost: les,
    gxx: gxx,
    gxy: gxy,
    gyy: gyy,
    sklonX: sklonX,
    sklonY: sklonY,
    podHrebenem: nejvyssi,
  );
}

int _bunek(double metru, double bunkaM) => math.max(1, (metru / bunkaM).round());

/// Potenciální proudění nad mírně zvlněným terénem h. Ve Fourierově prostoru má
/// řešení tvar u' = k (k · U) h / |k|, stačí tedy tři pevná pole.
(Float32List, Float32List, Float32List) _odezvaTerenu(Float32List vyska, double bunkaM) {
  const pocet = _n * _n;
  var prumer = 0.0;
  for (final v in vyska) {
    prumer += v / pocet;
  }
  // Transformace bere mřížku jako opakující se, okraje proto plynule srovnáme.
  double nabeh(int i) {
    final d = math.min(i, _n - 1 - i) / (_n * OblastVetru.okraj);
    return d >= 1 ? 1 : 0.5 - 0.5 * math.cos(math.pi * d);
  }

  final re = Float64List(pocet), im = Float64List(pocet);
  for (var y = 0; y < _n; y++) {
    for (var x = 0; x < _n; x++) {
      re[y * _n + x] = (vyska[y * _n + x] - prumer) * nabeh(x) * nabeh(y);
    }
  }
  fourier2d(re, im, _n);

  final aRe = Float64List(pocet), aIm = Float64List(pocet);
  final bRe = Float64List(pocet), bIm = Float64List(pocet);
  const vyskaNadZemi = 10.0;
  // Hory a údolí širší než tohle už zná předpovědní model (buňka asi 2 km).
  const znaModel = 8000.0;
  final krok = 2 * math.pi / (_n * bunkaM);
  for (var y = 0; y < _n; y++) {
    final ky = (y <= _n ~/ 2 ? y : y - _n) * krok;
    for (var x = 0; x < _n; x++) {
      final kx = (x <= _n ~/ 2 ? x : x - _n) * krok;
      final k = math.sqrt(kx * kx + ky * ky);
      if (k == 0) continue;
      final p = y * _n + x;
      final siroke = k * znaModel / (2 * math.pi);
      final f = math.exp(-k * vyskaNadZemi) * (1 - math.exp(-siroke * siroke)) / k;
      final xx = kx * kx * f, yy = ky * ky * f, xy = kx * ky * f;
      // Dvě reálná pole jednou transformací: gxx v reálné, gyy v imaginární části.
      aRe[p] = xx * re[p] - yy * im[p];
      aIm[p] = xx * im[p] + yy * re[p];
      bRe[p] = xy * re[p];
      bIm[p] = xy * im[p];
    }
  }
  fourier2d(aRe, aIm, _n, zpet: true);
  fourier2d(bRe, bIm, _n, zpet: true);
  return (Float32List.fromList(aRe), Float32List.fromList(bRe), Float32List.fromList(aIm));
}

/// Průměr ve čtverci o poloměru [r] buněk.
Float32List _rozmaz(Float32List vstup, int r) => _poOsach(vstup, (cti, zapis) {
  var soucet = 0.0;
  for (var i = -r; i <= r; i++) {
    soucet += cti(i.clamp(0, _n - 1));
  }
  for (var i = 0; i < _n; i++) {
    zapis(i, soucet / (2 * r + 1));
    soucet += cti(math.min(i + r + 1, _n - 1)) - cti(math.max(i - r, 0));
  }
});

/// Největší hodnota ve čtverci o poloměru [r] buněk.
Float32List _maximum(Float32List vstup, int r) => _poOsach(vstup, (cti, zapis) {
  for (var i = 0; i < _n; i++) {
    var m = double.negativeInfinity;
    for (var k = math.max(i - r, 0); k <= math.min(i + r, _n - 1); k++) {
      m = math.max(m, cti(k));
    }
    zapis(i, m);
  }
});

/// Použije jednorozměrný filtr nejdřív na řádky, pak na sloupce.
Float32List _poOsach(
  Float32List vstup,
  void Function(double Function(int i) cti, void Function(int i, double v) zapis) filtr,
) {
  var zdroj = vstup;
  for (final (krok, skok) in [(1, _n), (_n, 1)]) {
    final cil = Float32List(_n * _n);
    final z = zdroj;
    for (var r = 0; r < _n; r++) {
      filtr((i) => z[r * skok + i * krok], (i, v) => cil[r * skok + i * krok] = v);
    }
    zdroj = cil;
  }
  return zdroj;
}

/// Předpověď v jedné hodině pro celé území: vítr v síti 3 × 3 místa po řádcích
/// od severu (rychlost v m/s, směr odkud fouká ve stupních) a oblačnost 0 až 1.
class PodminkyVetru {
  const PodminkyVetru({required this.cas, required this.rychlost, required this.smer, required this.oblacnost});

  final DateTime cas;
  final List<double> rychlost;
  final List<double> smer;
  final double oblacnost;
}

/// Spočtený vítr v celém území.
class PoleVetru {
  const PoleVetru(this.oblast, this.x, this.y);

  final OblastVetru oblast;

  /// Složky větru v m/s, kam fouká: x na východ, y na jih.
  final Float32List x;
  final Float32List y;

  /// Vítr v bodě mřížky, plynule mezi buňkami. Null mimo území.
  ({double x, double y})? vMrizce(double gx, double gy) {
    final px = gx - 0.5, py = gy - 0.5;
    if (!(px >= 0 && py >= 0 && px < _n - 1 && py < _n - 1)) return null;
    final ix = px.toInt(), iy = py.toInt();
    final fx = px - ix, fy = py - iy;
    final p = iy * _n + ix;
    double mezi(Float32List f) =>
        (f[p] * (1 - fx) + f[p + 1] * fx) * (1 - fy) + (f[p + _n] * (1 - fx) + f[p + _n + 1] * fx) * fy;
    return (x: mezi(x), y: mezi(y));
  }
}

/// Směr, odkud vítr fouká, ve stupních od severu.
double odkud(double x, double y) => (math.atan2(-x, y) * 180 / math.pi + 360) % 360;

/// Spočte místní vítr. Bez terénu ([teren] null) vrátí jen vítr z předpovědi.
PoleVetru spoctiVitr(OblastVetru oblast, TerenVetru? teren, PodminkyVetru podminky) {
  final vx = Float32List(_n * _n), vy = Float32List(_n * _n);

  // Vítr z předpovědi po složkách, protože směr 350° a 10° zprůměrovat nejde.
  final modelX = <double>[], modelY = <double>[];
  for (var i = 0; i < 9; i++) {
    final uhel = podminky.smer[i] * math.pi / 180;
    modelX.add(-podminky.rychlost[i] * math.sin(uhel));
    modelY.add(podminky.rychlost[i] * math.cos(uhel));
  }

  final stredX = modelX[4], stredY = modelY[4];
  final sila = math.sqrt(stredX * stredX + stredY * stredY);
  final teplo = _Teplo(oblast, podminky, sila);
  final zavetri = teren == null || sila < 0.05 ? null : _Zavetri(teren, stredX / sila, stredY / sila);

  for (var y = 0; y < _n; y++) {
    final qy = (y + 0.5) / _n * 2;
    final ry = math.min(qy.toInt(), 1), fy = qy - ry;
    for (var x = 0; x < _n; x++) {
      final qx = (x + 0.5) / _n * 2;
      final rx = math.min(qx.toInt(), 1), fx = qx - rx;
      final m = ry * 3 + rx;
      double mezi(List<double> f) =>
          (f[m] * (1 - fx) + f[m + 1] * fx) * (1 - fy) + (f[m + 3] * (1 - fx) + f[m + 4] * fx) * fy;
      var ux = mezi(modelX), uy = mezi(modelY);

      final p = y * _n + x;
      if (teren != null) {
        final u = math.sqrt(ux * ux + uy * uy);
        // 1. Obtékání terénu. Vztah platí pro mírné svahy, na prudkých by
        // přeháněl, změna proto nepřekročí 90 % rychlosti větru.
        var dx = (teren.gxx[p] * ux + teren.gxy[p] * uy) / teplo.promichani;
        var dy = (teren.gxy[p] * ux + teren.gyy[p] * uy) / teplo.promichani;
        final pomer = u == 0 ? 0.0 : math.sqrt(dx * dx + dy * dy) / (0.9 * u);
        final brzda = 1 / math.sqrt(1 + pomer * pomer);
        // 2. a 3. Závětří a les.
        final f = zavetri?.podil(x, y) ?? 1;
        ux = (ux + dx * brzda) * f;
        uy = (uy + dy * brzda) * f;
        // 4. Stékání a stoupání vzduchu po svahu.
        (dx, dy) = teplo.poSvahu(teren, p);
        ux += dx;
        uy += dy;
      }
      vx[p] = ux;
      vy[p] = uy;
    }
  }
  return PoleVetru(oblast, vx, vy);
}

/// Zeslabení větru za překážkou a v lese.
class _Zavetri {
  _Zavetri(this.teren, double smerX, double smerY) {
    // Několik míst proti větru, blízko hustěji. Dál než 600 m překážka necloní.
    for (final m in const [0.0, 30.0, 60.0, 100.0, 160.0, 250.0, 400.0, 600.0]) {
      final d = m == 0 ? 1.0 : m / teren.bunkaM;
      final x = (-smerX * d).round(), y = (-smerY * d).round();
      final metru = math.sqrt(x * x + y * y) * teren.bunkaM;
      if (metru == 0 || _mista.any((a) => a.x == x && a.y == y)) continue;
      _mista.add((x: x, y: y, metru: metru));
    }
  }

  final TerenVetru teren;
  final _mista = <({int x, int y, double metru})>[];

  /// Jaká část rychlosti zbude. Konstanta 0,15 odpovídá měřením za větrolamy:
  /// 5 výšek stromů za lesem asi polovina, 10 výšek dvě třetiny.
  double podil(int x, int y) {
    final p = y * _n + x;
    final h = teren.vyska[p];
    // Porost přímo nad místem, 25 m vysoký les pustí k zemi asi 13 % větru.
    var sklon = teren.porost[p] / 25;
    for (final m in _mista) {
      final px = (x + m.x).clamp(0, _n - 1), py = (y + m.y).clamp(0, _n - 1);
      final s = (teren.povrch[py * _n + px] - h) / m.metru;
      if (s > sklon) sklon = s;
    }
    // Na návětrném svahu je terén proti větru níž, tam nic necloní.
    return 1 / (1 + math.max(0, sklon) / 0.15);
  }
}

/// Vliv denní doby: jak moc slunce ohřívá svahy nebo jak se v noci ochlazují.
class _Teplo {
  _Teplo(OblastVetru oblast, PodminkyVetru podminky, double silaVetru) {
    final stred = oblast.stred;
    final slunce = polohaSlunce(podminky.cas, stred.lat, stred.lon);
    final jasno = 1 - 0.75 * podminky.oblacnost.clamp(0.0, 1.0);
    // Svahy se začnou ochlazovat, už když je slunce těsně nad obzorem.
    _noc = ((5 - slunce.vyska) / 7).clamp(0.0, 1.0) * jasno;
    _den = ((slunce.vyska - 5) / 5).clamp(0.0, 1.0) * jasno;
    final v = slunce.vyska * math.pi / 180, a = slunce.azimut * math.pi / 180;
    _slunceX = math.cos(v) * math.sin(a);
    _slunceY = -math.cos(v) * math.cos(a);
    _slunceZ = math.sin(v);
    // Silnější vítr vzduch promíchá a proudění po svahu zanikne.
    final klid = 1 / (1 + silaVetru * silaVetru / 9);
    _podil = klid;
    promichani = 1 - 0.45 * _noc * klid;
  }

  late final double _noc;
  late final double _den;
  late final double _podil;
  late final double _slunceX, _slunceY, _slunceZ;

  /// 1 = promíchaný vzduch. Menší číslo = klidná noc, vzduch se nechce zvedat
  /// přes kopce a obtéká je stranou.
  late final double promichani;

  (double, double) poSvahu(TerenVetru teren, int p) {
    final sx = teren.sklonX[p], sy = teren.sklonY[p];
    final sklon = math.sqrt(sx * sx + sy * sy);
    if (sklon < 1e-4) return (0, 0);

    // Oslunění svahu: jak kolmo na něj slunce svítí.
    final osluneni = (_slunceZ - _slunceX * sx - _slunceY * sy) / math.sqrt(1 + sklon * sklon);
    // Rychlost = třetí odmocnina z (tepelný tok · převýšení / tření). Tok ve
    // W/m²: v jasné noci asi 45, na plném slunci asi 350. Tření při stoupání
    // je mnohem větší než při stékání (0,4 proti 0,0101). Vztah platí pro celou
    // stékající vrstvu, u země a v členitém terénu počítáme se 70 %.
    final spad = teren.podHrebenem[p];
    const vzduch = 9.81 / (1.2 * 1005 * 285);
    final dolu = 0.7 * _odmocnina3(45 * _noc * spad * vzduch / 0.0101);
    final vzhuru = 0.7 * _odmocnina3(350 * _den * math.max(0, osluneni) * spad * vzduch / 0.4);

    final porost = 1 - 0.4 * (teren.porost[p] / 15).clamp(0.0, 1.0);
    // Na rovině (sklon pod pár procent) proudění po svahu není.
    final rychlost = (vzhuru - dolu) * _podil * porost * _tanh(sklon / 0.06) / sklon;
    return (sx * rychlost, sy * rychlost);
  }

  static double _odmocnina3(double x) => x <= 0 ? 0 : math.pow(x, 1 / 3).toDouble();
  static double _tanh(double x) {
    final e = math.exp(-2 * x);
    return (1 - e) / (1 + e);
  }
}
