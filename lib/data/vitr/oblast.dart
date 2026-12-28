/// Čtvercové území, pro které se počítá místní vítr, a převod mezi zeměpisnými
/// souřadnicemi a jeho mřížkou.
library;

import 'dart:math' as math;

import '../../core/geo.dart';

/// Poloměr Země v zobrazení Web Mercator (EPSG:3857).
const _r = 6378137.0;

double mercatorX(double lon) => _r * lon * math.pi / 180;
double mercatorY(double lat) => _r * math.log(math.tan(math.pi / 4 + lat * math.pi / 360));

/// Území má [bodu] × [bodu] buněk. Leží na pevné síti, takže se při malém
/// posunu mapy použije znovu a nic se nestahuje.
class OblastVetru {
  const OblastVetru(this.uroven, this.i, this.j);

  /// Buněk na stranu. Mocnina dvou kvůli Fourierově transformaci.
  static const bodu = 256;

  /// Úrovně 0 až 2: strana v ČR asi 6, 13 a 25 km, buňka asi 25, 50 a 100 m.
  static const uroven0 = 10000.0;
  static const maxUroven = 2;

  /// Území se posouvá po osminách strany.
  static const _dilu = 8;

  /// Vítr u kraje území je nepřesný, tak velkou část strany proto neukazujeme.
  static const okraj = 0.06;

  final int uroven;
  final int i;
  final int j;

  /// Strana v jednotkách Web Mercatoru.
  double get strana => uroven0 * (1 << uroven);
  double get zapadX => i * strana / _dilu;
  double get severY => j * strana / _dilu + strana;

  Souradnice get stred => souradnice(bodu / 2, bodu / 2);

  /// Skutečná velikost buňky v metrech (Mercator směrem k pólu zvětšuje).
  double get bunkaM => strana / bodu * math.cos(stred.lat * math.pi / 180);

  String get klic => '${uroven}_${i}_$j';

  static OblastVetru? zKlice(String s) {
    final c = [for (final x in s.split('_')) int.tryParse(x)];
    return c.length == 3 && !c.contains(null) ? OblastVetru(c[0]!, c[1]!, c[2]!) : null;
  }

  /// Nejmenší území, do kterého se výřez mapy vejde. Null = mapa je oddálená
  /// tak, že místní vítr nemá smysl počítat.
  static OblastVetru? pro(Vyrez v) {
    final x = (mercatorX(v.zapad) + mercatorX(v.vychod)) / 2;
    final y = (mercatorY(v.jih) + mercatorY(v.sever)) / 2;
    for (var u = 0; u <= maxUroven; u++) {
      final s = uroven0 * (1 << u);
      final o = OblastVetru(u, ((x - s / 2) / s * _dilu).round(), ((y - s / 2) / s * _dilu).round());
      if (o.pokryva(v)) return o;
    }
    return null;
  }

  /// Celý výřez leží v té části území, kde výpočet platí.
  bool pokryva(Vyrez v) {
    final m = strana * okraj;
    return mercatorX(v.zapad) >= zapadX + m &&
        mercatorX(v.vychod) <= zapadX + strana - m &&
        mercatorY(v.sever) <= severY - m &&
        mercatorY(v.jih) >= severY - strana + m;
  }

  /// Poloha v mřížce: x roste na východ, y na jih.
  ({double x, double y}) mrizka(Souradnice s) =>
      (x: (mercatorX(s.lon) - zapadX) / strana * bodu, y: (severY - mercatorY(s.lat)) / strana * bodu);

  Souradnice souradnice(double x, double y) {
    final mx = zapadX + x / bodu * strana, my = severY - y / bodu * strana;
    return (lat: (2 * math.atan(math.exp(my / _r)) - math.pi / 2) * 180 / math.pi, lon: mx / _r * 180 / math.pi);
  }

  @override
  bool operator ==(Object other) => other is OblastVetru && other.klic == klic;

  @override
  int get hashCode => klic.hashCode;
}
